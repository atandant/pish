/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * basename -- last path component, optional suffix strip.
 * dirname is the complementary prefix helper in dirname.c.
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
	char *suffix;
	char *base;
	unsigned len;
	unsigned slen;
	unsigned end;
	unsigned start;

	pish_init(argv[0]);
	if (argc < 2) {
		pish_warn("missing operand");
		return 2;
	}
	if (argc > 3) {
		pish_warn1("extra operand", argv[3]);
		return 2;
	}

	path = argv[1];
	suffix = 0;
	if (argc == 3)
		suffix = argv[2];

	len = strlen(path);
	if (len == 0) {
		base = ".";
		len = 1;
	} else {
		end = len;
		while (end > 1 && path[end - 1] == '/')
			end--;
		start = end;
		while (start > 0 && path[start - 1] != '/')
			start--;
		if (start == end && path[0] == '/') {
			base = "/";
			len = 1;
		} else {
			base = path + start;
			len = end - start;
		}
	}

	if (suffix != 0) {
		slen = strlen(suffix);
		if (slen > 0 && slen < len && memcmp(base + len - slen, suffix, slen) == 0)
			len -= slen;
	}

	if (putline(base, len) < 0) {
		pish_warn_errno("write");
		return 1;
	}
	return 0;
}
