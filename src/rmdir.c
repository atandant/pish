/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * rmdir -- remove empty directories only (no -p tree walk).
 * Trailing slashes are stripped before removing the final component.
 */

#include "pish.h"

#include <stdlib.h>
#include <string.h>
#include <unistd.h>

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
trim_parent(path)
char *path;
{
	char *p;

	trim_trailing_slashes(path);
	p = strrchr(path, '/');
	if (p == 0)
		return 0;
	if (p == path && *p == '/')
		return 0;
	*p = '\0';
	trim_trailing_slashes(path);
	return path[0] != '\0';
}

static int
remove_one(path, parents)
char *path;
int parents;
{
	char *parent;
	int status;

	if (rmdir(path) < 0) {
		pish_warn_errno1("rmdir", path);
		return 1;
	}
	if (!parents)
		return 0;

	parent = pish_xstrdup(path);
	status = 0;
	while (trim_parent(parent)) {
		if (rmdir(parent) < 0) {
			pish_warn_errno1("rmdir", parent);
			status = 1;
			break;
		}
	}
	free(parent);
	return status;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int parents;
	int status;

	pish_init(argv[0]);
	parents = 0;
	while ((c = pish_getopt(argc, argv, "p")) != -1) {
		if (c == 'p')
			parents = 1;
		else {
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
		if (remove_one(argv[pish_optind], parents) != 0)
			status = 1;
		pish_optind++;
	}
	return status;
}
