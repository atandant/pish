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
#include <string.h>

static int
check_parse(desc, in, want, ok_parse)
char *desc;
char *in;
unsigned want;
int ok_parse;
{
	unsigned got;
	int r;

	r = pish_parse_octal_mode(in, &got);
	if ((ok_parse && r == 0 && got == want) || (!ok_parse && r < 0)) {
		printf("ok - %s\n", desc);
		return 0;
	}
	printf("not ok - %s\n", desc);
	return 1;
}

static int
selftest()
{
	int fail;

	fail = 0;
	fail |= check_parse("parse mode accepts plain octal", "755", 0755, 1);
	fail |= check_parse("parse mode accepts leading zero", "0755", 0755, 1);
	fail |= check_parse("parse mode accepts bare zero", "0", 0, 1);
	fail |= check_parse("parse mode rejects invalid digit", "778", 0, 0);
	fail |= check_parse("parse mode rejects empty input", "", 0, 0);
	fail |= check_parse("parse mode rejects oversized mode", "10000", 0, 0);
	return fail;
}

int
main(argc, argv)
int argc;
char **argv;
{
	unsigned v;

	if (argc == 1)
		return selftest();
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
