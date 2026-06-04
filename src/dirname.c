/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * dirname -- all but the last path component; see basename.c for the tail.
 */

#include "pish.h"

#include <string.h>

static int
putline(s, n)
char *s;
unsigned n;
{
	if (pish_full_write(1, s, n) < 0)
		return -1;
	if (pish_full_write(1, "\n", 1) < 0)
		return -1;
	return 0;
}

int
main(argc, argv)
int argc;
char **argv;
{
	char *path;
	unsigned len;
	unsigned end;

	pish_init(argv[0]);
	if (argc < 2) {
		pish_warn("missing operand");
		return 2;
	}
	if (argc > 2) {
		pish_warn1("extra operand", argv[2]);
		return 2;
	}

	path = argv[1];
	len = strlen(path);
	if (len == 0) {
		if (putline(".", 1) < 0)
			goto write_error;
		return 0;
	}

	end = len;
	while (end > 1 && path[end - 1] == '/')
		end--;
	while (end > 0 && path[end - 1] != '/')
		end--;
	if (end == 0) {
		if (putline(".", 1) < 0)
			goto write_error;
		return 0;
	}
	while (end > 1 && path[end - 1] == '/')
		end--;
	if (putline(path, end) < 0)
		goto write_error;
	return 0;

write_error:
	pish_warn_errno("write");
	return 1;
}
