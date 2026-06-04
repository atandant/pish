/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * ACK linux386 directory iteration via the getdents(2) syscall.
 *
 * The platform libc lacks opendir/readdir.  This module implements the
 * minimal DIR API declared in include/compat/ack-linux386/dirent.h using
 * a single dirent buffer per DIR and kernel records in pish_linux_dirent
 * layout.  Entries with d_ino == 0 are skipped (deleted-in-flight names).
 *
 * opendir uses O_NONBLOCK so a directory that is also a FIFO does not
 * block the utility at open time (same rationale as touch's create path).
 */

#include <dirent.h>

#include <errno.h>
#include <fcntl.h>
#include <stdlib.h>
#include <unistd.h>

#define PISH_NR_GETDENTS 141
#define PISH_DIRENT_BUFSIZ 4096

typedef unsigned long pish_quad;

extern pish_quad _syscall(int op, pish_quad p1, pish_quad p2, pish_quad p3);

struct pish_linux_dirent {
	long d_ino;
	long d_off;
	unsigned short d_reclen;
	char d_name[1];
};

struct pish_compat_DIR {
	int fd;
	int pos;
	int end;
	int eof;
	char buf[PISH_DIRENT_BUFSIZ];
	struct dirent ent;
};

static int
pish_getdents(fd, buf, n)
int fd;
char *buf;
unsigned n;
{
	return (int)_syscall(PISH_NR_GETDENTS, (pish_quad)fd, (pish_quad)buf,
	    (pish_quad)n);
}

static int
pish_fill_dir(d)
DIR *d;
{
	int n;

	if (d == 0) {
		errno = EBADF;
		return -1;
	}
	if (d->eof)
		return 0;
	n = pish_getdents(d->fd, d->buf, sizeof(d->buf));
	if (n < 0)
		return -1;
	if (n == 0) {
		d->eof = 1;
		d->pos = 0;
		d->end = 0;
		return 0;
	}
	d->pos = 0;
	d->end = n;
	return n;
}

DIR *
opendir(path)
const char *path;
{
	DIR *d;
	int fd;
	int n;
	int e;

	fd = open(path, O_RDONLY | O_NONBLOCK);
	if (fd < 0)
		return 0;

	d = malloc(sizeof(*d));
	if (d == 0) {
		e = errno;
		close(fd);
		errno = e;
		return 0;
	}

	d->fd = fd;
	d->pos = 0;
	d->end = 0;
	d->eof = 0;

	n = pish_fill_dir(d);
	if (n < 0) {
		e = errno;
		close(fd);
		free(d);
		errno = e;
		return 0;
	}

	return d;
}

struct dirent *
readdir(d)
DIR *d;
{
	struct pish_linux_dirent *le;
	unsigned reclen;
	unsigned nameoff;
	unsigned namelen;
	unsigned i;

	if (d == 0) {
		errno = EBADF;
		return 0;
	}

	for (;;) {
		if (d->pos >= d->end) {
			if (pish_fill_dir(d) <= 0)
				return 0;
		}

		le = (struct pish_linux_dirent *)(d->buf + d->pos);
		reclen = le->d_reclen;
		if (reclen < sizeof(*le) || d->pos + reclen > d->end) {
			errno = EIO;
			return 0;
		}
		nameoff = (unsigned)((char *)le->d_name - (char *)le);
		if (nameoff >= reclen) {
			errno = EIO;
			return 0;
		}
		namelen = reclen - nameoff;
		d->pos += reclen;

		if (le->d_ino == 0)
			continue;

		for (i = 0; i < PISH_NAME_MAX && i < namelen &&
		    le->d_name[i] != '\0'; i++)
			d->ent.d_name[i] = le->d_name[i];
		if (i == namelen) {
			errno = EIO;
			return 0;
		}
		if (i == PISH_NAME_MAX && le->d_name[i] != '\0') {
			errno = EIO;
			return 0;
		}
		d->ent.d_name[i] = '\0';
		return &d->ent;
	}
}

int
closedir(d)
DIR *d;
{
	int r;
	int e;

	if (d == 0) {
		errno = EBADF;
		return -1;
	}

	r = close(d->fd);
	e = errno;
	free(d);
	if (r < 0) {
		errno = e;
		return -1;
	}
	return 0;
}
