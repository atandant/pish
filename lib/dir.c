/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <dirent.h>
#include <errno.h>
#include <stdlib.h>

/*
 * Thin wrapper around the opendir family that centralizes two recurring
 * footguns:
 *
 *   1. readdir's "NULL means EOF or error" ambiguity.  POSIX says the
 *      caller must set errno = 0 before each readdir call and inspect
 *      errno after a NULL return to distinguish.  Easy to forget; we
 *      do it in one place.
 *
 *   2. struct dirent's d_type, d_ino, d_reclen are non-portable.
 *      Returning only the name forces callers to stat() if they need
 *      type info, which is the only portable path on ACK targets.
 *
 * The struct is opaque to callers (forward-declared in pish.h).  All
 * access goes through pish_dir_* functions.
 */

struct pish_dir {
	DIR *dir;
	int err;
};

struct pish_dir *
pish_dir_open(path)
char *path;
{
	struct pish_dir *d;
	DIR *raw;

	raw = opendir(path);
	if (raw == 0)
		return 0;
	d = pish_xmalloc(sizeof(*d));
	d->dir = raw;
	d->err = 0;
	return d;
}

char *
pish_dir_next(d)
struct pish_dir *d;
{
	struct dirent *e;

	if (d == 0 || d->dir == 0)
		return 0;
	errno = 0;
	e = readdir(d->dir);
	if (e == 0) {
		d->err = errno;
		return 0;
	}
	return e->d_name;
}

int
pish_dir_error(d)
struct pish_dir *d;
{
	if (d == 0)
		return 0;
	return d->err;
}

int
pish_dir_close(d)
struct pish_dir *d;
{
	int r;

	if (d == 0)
		return 0;
	r = 0;
	if (d->dir != 0)
		r = closedir(d->dir);
	free(d);
	return r;
}
