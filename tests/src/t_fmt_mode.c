/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * Helper for tests/15-lib-fmt-mode.sh.
 *
 * Usage: t_fmt_mode <octal-mode-with-type-bits>
 *
 * The argument is the raw st_mode in octal: include the S_IFMT bits
 * (e.g. 0100755 for a regular file with rwxr-xr-x).  Prints the
 * 10-character mode string followed by a newline.  Always exits 0.
 */

#include "pish.h"

#include <stdio.h>
#include <stdlib.h>

int
main(argc, argv)
int argc;
char **argv;
{
	char out[11];
	unsigned long m;
	char *end;

	if (argc != 2) {
		printf("err\n");
		return 0;
	}
	m = strtoul(argv[1], &end, 8);
	if (end == argv[1] || *end != '\0') {
		printf("err\n");
		return 0;
	}
	pish_fmt_mode((unsigned)m, out);
	printf("%s\n", out);
	return 0;
}
