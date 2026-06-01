/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * Helper for tests/14-lib-parse-mode.sh.
 *
 * Usage: t_parse_mode <octal-string>
 * Prints the parsed value as a bare unsigned octal followed by a
 * newline on success; prints "err\n" on parse failure.  Always exits 0
 * so the test script can use a single output diff to assert behavior.
 */

#include "pish.h"

#include <stdio.h>

int
main(argc, argv)
int argc;
char **argv;
{
	unsigned v;

	if (argc != 2) {
		printf("err\n");
		return 0;
	}
	if (pish_parse_octal_mode(argv[1], &v) < 0) {
		printf("err\n");
		return 0;
	}
	printf("%o\n", v);
	return 0;
}
