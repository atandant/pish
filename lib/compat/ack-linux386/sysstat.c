/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * Thin syscall wrappers for ACK linux386 where libc stat/mkdir/chmod are
 * missing or incomplete.  Syscall numbers match the linux386 ACK target.
 * Normal gcc/tcc builds link the host libc instead and omit these objects.
 */

#include <sys/stat.h>

#define PISH_NR_CHMOD 15
#define PISH_NR_MKDIR 39
#define PISH_NR_UMASK 60
#define PISH_NR_STAT 106
#define PISH_NR_LSTAT 107
#define PISH_NR_FSTAT 108

typedef unsigned long pish_quad;

extern pish_quad _syscall(int op, pish_quad p1, pish_quad p2, pish_quad p3);

int
stat(path, buf)
const char *path;
struct stat *buf;
{
	return (int)_syscall(PISH_NR_STAT, (pish_quad)path, (pish_quad)buf, 0);
}

int
lstat(path, buf)
const char *path;
struct stat *buf;
{
	return (int)_syscall(PISH_NR_LSTAT, (pish_quad)path, (pish_quad)buf, 0);
}

int
fstat(fd, buf)
int fd;
struct stat *buf;
{
	return (int)_syscall(PISH_NR_FSTAT, (pish_quad)fd, (pish_quad)buf, 0);
}

int
chmod(path, mode)
const char *path;
mode_t mode;
{
	return (int)_syscall(PISH_NR_CHMOD, (pish_quad)path, (pish_quad)mode, 0);
}

int
mkdir(path, mode)
const char *path;
mode_t mode;
{
	return (int)_syscall(PISH_NR_MKDIR, (pish_quad)path, (pish_quad)mode, 0);
}

mode_t
umask(mask)
mode_t mask;
{
	return (mode_t)_syscall(PISH_NR_UMASK, (pish_quad)mask, 0, 0);
}
