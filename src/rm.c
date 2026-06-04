/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <sys/stat.h>
#include <unistd.h>

#ifndef S_ISDIR
#define S_ISDIR(m) (((m) & S_IFMT) == S_IFDIR)
#endif

/*
 * rm -- unlink files only (no -r).
 *
 * Refuses "." and ".." by operand string.  Directories are detected after
 * unlink fails: we stat() the path to emit "is a directory" instead of a
 * generic unlink error.  -f ignores ENOENT only; other errors are reported.
 */

static int
is_dir(name)
char *name;
{
	struct stat st;

	if (stat(name, &st) < 0)
		return 0;
	if (S_ISDIR(st.st_mode))
		return 1;
	return 0;
}

static int
remove_one(name, force)
char *name;
int force;
{
	int e;

	if (pish_is_dot_or_dotdot(name)) {
		pish_warn1("refusing to remove", name);
		return 1;
	}

	if (unlink(name) == 0)
		return 0;

	e = errno;
	if (force && e == ENOENT)
		return 0;

	errno = e;
	if (is_dir(name)) {
		pish_warn1("is a directory", name);
		return 1;
	}

	errno = e;
	pish_warn_errno1("remove", name);
	return 1;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int force;
	int status;

	pish_init(argv[0]);
	force = 0;
	while ((c = pish_getopt(argc, argv, "f")) != -1) {
		if (c == 'f')
			force = 1;
		else {
			pish_warn("unknown option");
			return 2;
		}
	}

	if (pish_optind == argc) {
		if (force)
			return 0;
		pish_warn("missing operand");
		return 2;
	}

	status = 0;
	while (pish_optind < argc) {
		if (remove_one(argv[pish_optind], force) != 0)
			status = 1;
		pish_optind++;
	}
	return status;
}
