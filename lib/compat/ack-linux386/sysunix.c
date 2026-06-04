/* SPDX-License-Identifier: GPL-2.0-only */

#include <errno.h>
#include <stddef.h>
#include <sys/types.h>
#include <utime.h>
#include <unistd.h>

#define PISH_NR_UTIME 30
#define PISH_NR_RMDIR 40
#define PISH_NR_READLINK 85
#define PISH_NR_GETCWD 183

typedef unsigned long pish_quad;

extern pish_quad _syscall(int op, pish_quad p1, pish_quad p2, pish_quad p3);

int
rmdir(path)
const char *path;
{
	return (int)_syscall(PISH_NR_RMDIR, (pish_quad)path, 0, 0);
}

int
utime(path, times)
const char *path;
const struct utimbuf *times;
{
	return (int)_syscall(PISH_NR_UTIME, (pish_quad)path, (pish_quad)times, 0);
}

int
readlink(path, buf, bufsiz)
const char *path;
char *buf;
size_t bufsiz;
{
	return (int)_syscall(PISH_NR_READLINK, (pish_quad)path, (pish_quad)buf,
	    (pish_quad)bufsiz);
}

char *
getcwd(buf, size)
char *buf;
size_t size;
{
	int r;

	if (buf == 0 || size == 0) {
		errno = EINVAL;
		return 0;
	}

	r = (int)_syscall(PISH_NR_GETCWD, (pish_quad)buf, (pish_quad)size, 0);
	if (r < 0)
		return 0;
	return buf;
}
