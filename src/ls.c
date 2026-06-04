/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * ls -- sorted one-name-per-line listing with optional -l metadata.
 *
 * Operand handling splits paths into "print as files" vs "open as
 * directories" (see file_kind).  Symlinks to directories are listed as
 * directory contents unless -l is set, in which case the symlink itself is
 * printed (POSIX/GNU convention for ls -l).  -d forces directory operands
 * to be printed as themselves, not opened.
 *
 * Hidden names: -a shows all including . and ..; -A shows dot names except
 * . and ..  Sorting is bytewise strcmp over entry names only.
 *
 * Internal status codes separate write failures (must not report success
 * after a partial listing) from per-operand stat/readlink errors.
 */

#include "pish.h"

#include <errno.h>
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <time.h>
#include <unistd.h>

#ifndef S_ISDIR
#define S_ISDIR(m) (((m) & S_IFMT) == S_IFDIR)
#endif
#ifndef S_ISLNK
#define S_ISLNK(m) (((m) & S_IFMT) == S_IFLNK)
#endif
#ifndef S_IFIFO
#define S_IFIFO 0010000
#endif
#ifndef S_IFSOCK
#define S_IFSOCK 0140000
#endif
#ifndef S_ISFIFO
#define S_ISFIFO(m) (((m) & S_IFMT) == S_IFIFO)
#endif
#ifndef S_ISSOCK
#define S_ISSOCK(m) (((m) & S_IFMT) == S_IFSOCK)
#endif
#ifndef S_IXUSR
#define S_IXUSR 0100
#define S_IXGRP 0010
#define S_IXOTH 0001
#endif

/* LS_WRITE aborts the current listing; LS_FAIL continues other operands. */
#define LS_OK 0
#define LS_FAIL 1
#define LS_WRITE 2

struct namev {
	char **v;
	size_t n;
	size_t cap;
};

struct ls_opts {
	int all;
	int almost_all;
	int directory;
	int longfmt;
	int classify;
};

struct file_kind {
	int dir;
	int link;
};

static void
namev_add(a, s, dup)
struct namev *a;
char *s;
int dup;
{
	size_t ncap;

	if (a->n == a->cap) {
		ncap = a->cap == 0 ? 8 : a->cap * 2;
		if (ncap < a->cap || ncap > (size_t)-1 / sizeof(a->v[0]))
			pish_die("out of memory");
		a->v = pish_xrealloc(a->v, ncap * sizeof(a->v[0]));
		a->cap = ncap;
	}
	if (dup)
		a->v[a->n] = pish_xstrdup(s);
	else
		a->v[a->n] = s;
	a->n++;
}

static void
namev_sort(a)
struct namev *a;
{
	size_t i;
	size_t j;
	char *t;

	for (i = 1; i < a->n; i++) {
		for (j = i; j > 0 && strcmp(a->v[j - 1], a->v[j]) > 0; j--) {
			t = a->v[j - 1];
			a->v[j - 1] = a->v[j];
			a->v[j] = t;
		}
	}
}

static void
namev_free(a, free_names)
struct namev *a;
int free_names;
{
	size_t i;

	if (free_names) {
		for (i = 0; i < a->n; i++)
			free(a->v[i]);
	}
	free(a->v);
	a->v = 0;
	a->n = 0;
	a->cap = 0;
}

static int
write_str(s)
char *s;
{
	return pish_full_write(1, s, strlen(s));
}

static int
write_line(s)
char *s;
{
	if (write_str(s) < 0)
		return -1;
	if (pish_full_write(1, "\n", 1) < 0)
		return -1;
	return 0;
}

static int
write_name_line(display, suffix)
char *display;
char suffix;
{
	char mark[2];

	if (write_str(display) < 0)
		return -1;
	if (suffix != 0) {
		mark[0] = suffix;
		mark[1] = '\0';
		if (write_str(mark) < 0)
			return -1;
	}
	if (pish_full_write(1, "\n", 1) < 0)
		return -1;
	return 0;
}

/*
 * GNU-style -F suffixes from lstat mode bits.
 */
static char
type_indicator(mode)
unsigned mode;
{
	if (S_ISDIR(mode))
		return '/';
	if (S_ISLNK(mode))
		return '@';
	if (S_ISFIFO(mode))
		return '|';
	if (S_ISSOCK(mode))
		return '=';
	if (S_ISREG(mode) && (mode & (S_IXUSR | S_IXGRP | S_IXOTH)))
		return '*';
	return 0;
}

static int
write_field(s)
char *s;
{
	if (write_str(s) < 0)
		return -1;
	if (pish_full_write(1, " ", 1) < 0)
		return -1;
	return 0;
}

/*
 * Grow a buffer until readlink fits.  ACK and glibc both may return the
 * full target in one call when the buffer is large enough; when not, we
 * double until the returned length is strictly less than cap.
 */
static char *
readlink_target(path)
char *path;
{
	char *buf;
	char *nbuf;
	size_t cap;
	ssize_t n;
	int err;

	cap = 128;
	buf = pish_xmalloc(cap + 1);
	for (;;) {
		n = readlink(path, buf, cap);
		if (n < 0) {
			err = errno;
			free(buf);
			errno = err;
			return 0;
		}
		if ((size_t)n < cap) {
			buf[n] = '\0';
			return buf;
		}
		if (cap > (size_t)-1 / 2 - 1) {
			free(buf);
			pish_die("out of memory");
		}
		cap *= 2;
		nbuf = pish_xrealloc(buf, cap + 1);
		buf = nbuf;
	}
}

static int
write_long_name(display, target, suffix)
char *display;
char *target;
char suffix;
{
	if (write_str(display) < 0)
		return -1;
	if (target != 0) {
		if (write_str(" -> ") < 0)
			return -1;
		if (write_str(target) < 0)
			return -1;
	}
	if (suffix != 0) {
		char mark[2];

		mark[0] = suffix;
		mark[1] = '\0';
		if (write_str(mark) < 0)
			return -1;
	}
	if (pish_full_write(1, "\n", 1) < 0)
		return -1;
	return 0;
}

static int
print_long(path, display, classify)
char *path;
char *display;
int classify;
{
	struct stat st;
	char *target;
	char mode[11];
	char nlink[32];
	char size[32];
	char tbuf[13];
	char suffix;
	time_t now;

	if (lstat(path, &st) < 0) {
		pish_warn_errno1("lstat", path);
		return LS_FAIL;
	}
	target = 0;
	if (S_ISLNK(st.st_mode)) {
		target = readlink_target(path);
		if (target == 0) {
			pish_warn_errno1("readlink", path);
			return LS_FAIL;
		}
	}
	pish_fmt_mode((unsigned)st.st_mode, mode);
	sprintf(nlink, "%lu", (unsigned long)st.st_nlink);
	sprintf(size, "%ld", (long)st.st_size);
	now = time(0);
	pish_fmt_ls_time((long)st.st_mtime, (long)now, tbuf);

	if (write_field(mode) < 0) {
		free(target);
		return LS_WRITE;
	}
	if (write_field(nlink) < 0) {
		free(target);
		return LS_WRITE;
	}
	if (write_field(pish_uid_name((unsigned)st.st_uid)) < 0) {
		free(target);
		return LS_WRITE;
	}
	if (write_field(pish_gid_name((unsigned)st.st_gid)) < 0) {
		free(target);
		return LS_WRITE;
	}
	if (write_field(size) < 0) {
		free(target);
		return LS_WRITE;
	}
	if (write_field(tbuf) < 0) {
		free(target);
		return LS_WRITE;
	}
	suffix = 0;
	if (classify)
		suffix = type_indicator((unsigned)st.st_mode);
	if (write_long_name(display, target, suffix) < 0) {
		free(target);
		return LS_WRITE;
	}
	free(target);
	return LS_OK;
}

static char *
join_path(dir, name)
char *dir;
char *name;
{
	char *p;
	size_t dlen;
	size_t nlen;
	int slash;

	dlen = strlen(dir);
	nlen = strlen(name);
	slash = dlen > 0 && dir[dlen - 1] != '/';
	p = pish_xmalloc(dlen + (size_t)slash + nlen + 1);
	memcpy(p, dir, dlen);
	if (slash)
		p[dlen++] = '/';
	memcpy(p + dlen, name, nlen + 1);
	return p;
}

static int
print_name(path, display, opts)
char *path;
char *display;
struct ls_opts *opts;
{
	struct stat st;
	char suffix;

	if (opts->longfmt)
		return print_long(path, display, opts->classify);
	if (!opts->classify) {
		if (write_line(display) < 0)
			return LS_WRITE;
		return LS_OK;
	}
	if (lstat(path, &st) < 0) {
		pish_warn_errno1("lstat", path);
		return LS_FAIL;
	}
	suffix = type_indicator((unsigned)st.st_mode);
	if (write_name_line(display, suffix) < 0)
		return LS_WRITE;
	return LS_OK;
}

static int
print_names(a, opts, dirpath)
struct namev *a;
struct ls_opts *opts;
char *dirpath;
{
	size_t i;
	char *path;
	int r;
	int status;

	status = LS_OK;
	for (i = 0; i < a->n; i++) {
		path = a->v[i];
		if (dirpath != 0 && opts->longfmt)
			path = join_path(dirpath, a->v[i]);
		r = print_name(path, a->v[i], opts);
		if (dirpath != 0 && opts->longfmt)
			free(path);
		if (r == LS_WRITE)
			return LS_WRITE;
		if (r != LS_OK)
			status = LS_FAIL;
	}
	return status;
}

static int
list_dir(path, opts)
char *path;
struct ls_opts *opts;
{
	struct pish_dir *d;
	struct namev names;
	char *name;
	int err;
	int status;

	names.v = 0;
	names.n = 0;
	names.cap = 0;
	d = pish_dir_open(path);
	if (d == 0) {
		pish_warn_errno1("open", path);
		return LS_FAIL;
	}

	while ((name = pish_dir_next(d)) != 0) {
		if (!opts->all && name[0] == '.') {
			if (!opts->almost_all)
				continue;
			if (pish_is_dot_or_dotdot(name))
				continue;
		}
		namev_add(&names, name, 1);
	}
	err = pish_dir_error(d);
	namev_sort(&names);
	status = print_names(&names, opts, path);
	namev_free(&names, 1);

	if (pish_dir_close(d) < 0 && status != LS_WRITE) {
		pish_warn_errno1("close", path);
		status = LS_FAIL;
	}
	if (status == LS_WRITE) {
		pish_warn_errno("write");
		return LS_WRITE;
	}
	if (err != 0) {
		errno = err;
		pish_warn_errno1("read", path);
		return LS_FAIL;
	}
	return status;
}

static int
print_header(path)
char *path;
{
	if (write_str(path) < 0)
		return -1;
	if (write_line(":") < 0)
		return -1;
	return 0;
}

/*
 * Classify an operand for the files-vs-dirs split.  stat() follows symlinks;
 * when it fails we lstat() once to detect a symlink to a missing target.
 * A second lstat after a successful stat detects a symlink to an existing
 * file (dir bit clear but link bit set) so "ls link-to-dir" opens the dir.
 */
static int
file_kind(path, kind)
char *path;
struct file_kind *kind;
{
	struct stat st;

	kind->dir = 0;
	kind->link = 0;

	if (stat(path, &st) < 0) {
		if (lstat(path, &st) < 0) {
			return -1;
		} else {
			kind->link = S_ISLNK(st.st_mode);
		}
	} else {
		kind->dir = S_ISDIR(st.st_mode);
	}

	if (!kind->link && lstat(path, &st) == 0)
		kind->link = S_ISLNK(st.st_mode);
	return 0;
}

int
main(argc, argv)
int argc;
char **argv;
{
	struct namev files;
	struct namev dirs;
	struct file_kind kind;
	struct ls_opts opts;
	int c;
	int headers;
	int printed;
	int r;
	int status;
	size_t i;
	size_t operands;

	pish_init(argv[0]);
	opts.all = 0;
	opts.almost_all = 0;
	opts.directory = 0;
	opts.longfmt = 0;
	opts.classify = 0;
	while ((c = pish_getopt(argc, argv, "1AadlF")) != -1) {
		if (c == 'a')
			opts.all = 1;
		else if (c == 'A')
			opts.almost_all = 1;
		else if (c == '1')
			;
		else if (c == 'd')
			opts.directory = 1;
		else if (c == 'l')
			opts.longfmt = 1;
		else if (c == 'F')
			opts.classify = 1;
		else {
			pish_warn("unknown option");
			return 2;
		}
	}

	if (pish_optind == argc) {
		if (opts.directory)
			r = print_name(".", ".", &opts);
		else
			r = list_dir(".", &opts);
		if (r == LS_WRITE) {
			pish_warn_errno("write");
			return 1;
		}
		if (r == LS_OK)
			return 0;
		return 1;
	}

	files.v = 0;
	files.n = 0;
	files.cap = 0;
	dirs.v = 0;
	dirs.n = 0;
	dirs.cap = 0;
	status = 0;
	operands = (size_t)(argc - pish_optind);

	/*
	 * Symlink-to-directory without -l: list the directory contents.
	 * Symlink-to-directory with -l: print the symlink line (files list).
	 * -d: always treat directory operands as single entries (files list).
	 */
	while (pish_optind < argc) {
		if (file_kind(argv[pish_optind], &kind) < 0) {
			pish_warn_errno1("stat", argv[pish_optind]);
			status = 1;
		} else if (kind.dir &&
		    !(kind.link && opts.longfmt) && !opts.directory) {
			namev_add(&dirs, argv[pish_optind], 0);
		} else {
			namev_add(&files, argv[pish_optind], 0);
		}
		pish_optind++;
	}

	namev_sort(&files);
	namev_sort(&dirs);
	headers = operands > 1 && dirs.n > 0;
	printed = 0;

	r = print_names(&files, &opts, 0);
	if (r == LS_WRITE) {
		pish_warn_errno("write");
		namev_free(&files, 0);
		namev_free(&dirs, 0);
		return 1;
	}
	if (r != LS_OK)
		status = 1;
	if (files.n > 0)
		printed = 1;

	for (i = 0; i < dirs.n; i++) {
		if (headers) {
			if (printed && write_line("") < 0) {
				pish_warn_errno("write");
				namev_free(&files, 0);
				namev_free(&dirs, 0);
				return 1;
			}
			if (print_header(dirs.v[i]) < 0) {
				pish_warn_errno("write");
				namev_free(&files, 0);
				namev_free(&dirs, 0);
				return 1;
			}
		}
		r = list_dir(dirs.v[i], &opts);
		if (r == LS_WRITE) {
			namev_free(&files, 0);
			namev_free(&dirs, 0);
			return 1;
		}
		if (r != LS_OK)
			status = 1;
		printed = 1;
	}

	namev_free(&files, 0);
	namev_free(&dirs, 0);
	return status;
}
