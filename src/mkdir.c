/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

#ifndef S_ISDIR
#define S_ISDIR(m) (((m) & S_IFMT) == S_IFDIR)
#endif

/*
 * POSIX mkdir -m specifies the final mode bits exactly, bypassing the
 * process umask.  mkdir(2) always masks with umask, so when -m is given
 * we follow up with chmod(2) on the new directory to enforce the
 * requested mode.  Without this step "mkdir -m 0777 d" silently produces
 * 0777 & ~umask, which is the wrong direction for the security-sensitive
 * cases (a script setting a deliberately permissive or deliberately
 * restrictive mode cannot rely on the result).
 *
 * For mkdir -p, -m is applied only to the final named directory.  Intermediate
 * parents use the normal mkdir(2) mode so that restrictive final modes such as
 * 000 do not make the remaining path impossible to create.
 */

static int
is_existing_dir(path)
char *path;
{
	struct stat st;

	if (stat(path, &st) < 0)
		return 0;
	return S_ISDIR(st.st_mode);
}

static int
mkdir_one(path, mode, mode_set, accept_existing)
char *path;
unsigned mode;
int mode_set;
int accept_existing;
{
	int e;

	if (mkdir(path, mode) == 0) {
		if (mode_set && chmod(path, mode) < 0) {
			pish_warn_errno1("chmod", path);
			return 1;
		}
		return 0;
	}

	e = errno;
	if (accept_existing && e == EEXIST && is_existing_dir(path))
		return 0;

	errno = e;
	pish_warn_errno1("mkdir", path);
	return 1;
}

static void
trim_trailing_slashes(path)
char *path;
{
	size_t n;

	n = strlen(path);
	while (n > 1 && path[n - 1] == '/') {
		path[n - 1] = '\0';
		n--;
	}
}

static int
mkdir_parents(path, mode, mode_set)
char *path;
unsigned mode;
int mode_set;
{
	char *buf;
	char *p;
	int status;

	buf = pish_xstrdup(path);
	trim_trailing_slashes(buf);
	status = 0;

	for (p = buf; *p != '\0'; p++) {
		if (*p != '/')
			continue;
		if (p == buf)
			continue;
		*p = '\0';
		if (buf[0] != '\0' && mkdir_one(buf, 0777, 0, 1) != 0) {
			status = 1;
			*p = '/';
			break;
		}
		*p = '/';
		while (p[1] == '/')
			p++;
	}

	if (status == 0)
		status = mkdir_one(buf, mode, mode_set, 1);
	free(buf);
	return status;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int parents;
	int mode_set;
	unsigned mode;
	int status;

	pish_init(argv[0]);
	mode = 0777;
	parents = 0;
	mode_set = 0;
	while ((c = pish_getopt(argc, argv, "m:p")) != -1) {
		if (c == 'm') {
			if (pish_parse_octal_mode(pish_optarg, &mode) < 0) {
				pish_warn1("invalid mode", pish_optarg);
				return 2;
			}
			mode_set = 1;
		} else if (c == 'p') {
			parents = 1;
		} else {
			pish_warn("unknown option");
			return 2;
		}
	}
	if (pish_optind == argc) {
		pish_warn("missing operand");
		return 2;
	}

	status = 0;
	while (pish_optind < argc) {
		if (parents) {
			if (mkdir_parents(argv[pish_optind], mode, mode_set) != 0)
				status = 1;
		} else if (mkdir_one(argv[pish_optind], mode, mode_set, 0) != 0)
			status = 1;
		pish_optind++;
	}
	return status;
}
