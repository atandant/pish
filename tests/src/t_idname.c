/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * Helper for tests/18-lib-idname.sh.
 *
 * Usage:  t_idname uid <id> [<id> ...]
 *         t_idname gid <id> [<id> ...]
 *
 * Looks up each id in turn through pish_uid_name or pish_gid_name and
 * prints "<id> <name>\n".  Exists to prove the negative-cache and
 * lookup paths return printable names without crashing.  We deliberately
 * do not assert on specific name strings (those depend on /etc/passwd)
 * - the test script chooses inputs whose result is predictable, like
 * the always-unmapped 4294967290 -> "4294967290".
 */

#include "pish.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int
check_name(desc, got, want)
char *desc;
char *got;
char *want;
{
	if (got != 0 && strcmp(got, want) == 0) {
		printf("ok - %s\n", desc);
		return 0;
	}
	printf("not ok - %s\n", desc);
	return 1;
}

static int
selftest()
{
	unsigned missing;
	char *name;
	int fail;

	fail = 0;
	missing = (unsigned)4294967290UL;
	name = pish_uid_name(missing);
	fail |= check_name("uid name falls back to decimal id", name, "4294967290");
	name = pish_uid_name(missing);
	fail |= check_name("uid name returns cached fallback", name, "4294967290");
	name = pish_gid_name(missing);
	fail |= check_name("gid name falls back to decimal id", name, "4294967290");
	name = pish_gid_name(missing);
	fail |= check_name("gid name returns cached fallback", name, "4294967290");
	return fail;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int i;
	unsigned id;
	char *name;
	int is_uid;

	if (argc == 1)
		return selftest();
	if (argc < 3) {
		fprintf(stderr, "usage: t_idname uid|gid <id> ...\n");
		return 2;
	}
	if (strcmp(argv[1], "uid") == 0)
		is_uid = 1;
	else if (strcmp(argv[1], "gid") == 0)
		is_uid = 0;
	else {
		fprintf(stderr, "first arg must be uid or gid\n");
		return 2;
	}

	for (i = 2; i < argc; i++) {
		id = (unsigned)strtoul(argv[i], 0, 10);
		if (is_uid)
			name = pish_uid_name(id);
		else
			name = pish_gid_name(id);
		printf("%u %s\n", id, name);
	}
	return 0;
}
