/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * Library unit test for pish_apply_mode (lib/mode.c).
 *
 * Run with no operands by the test harness: performs deterministic checks of
 * the octal and symbolic mode engine and exits non-zero on any failure.
 */

#include "pish.h"

#include <stdio.h>

static int
check(desc, spec, base, umask_val, want, ok_parse)
char *desc;
char *spec;
unsigned base;
unsigned umask_val;
unsigned want;
int ok_parse;
{
	unsigned got;
	int r;

	r = pish_apply_mode(spec, base, umask_val, &got);
	if ((ok_parse && r == 0 && got == want) || (!ok_parse && r < 0)) {
		printf("ok - %s\n", desc);
		return 0;
	}
	printf("not ok - %s (got %o r=%d)\n", desc, got, r);
	return 1;
}

static int
selftest()
{
	int fail;

	fail = 0;

	/* octal form is absolute and ignores base. */
	fail |= check("octal 755", "755", 0644, 022, 0755, 1);
	fail |= check("octal 0644 leading zero", "0644", 0777, 022, 0644, 1);
	fail |= check("octal preserves special bits", "4755", 0, 0, 04755, 1);

	/* symbolic relative ops against base. */
	fail |= check("u+x sets owner execute", "u+x", 0644, 0, 0744, 1);
	fail |= check("go-w clears group/other write", "go-w", 0666, 0,
		0644, 1);
	fail |= check("a=r sets all to read only", "a=r", 0751, 0, 0444, 1);
	fail |= check("= clause clears who then sets", "u=rw", 0751, 0,
		0651, 1);
	fail |= check("empty perm with = clears class", "u=", 0751, 0,
		0051, 1);

	/* comma-separated clauses apply left to right. */
	fail |= check("comma clauses", "u+rw,g-r", 0044, 0, 0604, 1);
	fail |= check("multiple ops in one clause", "u+x-w", 0666, 0,
		0566, 1);

	/* symbolic preserves existing special bits (07000). */
	fail |= check("symbolic keeps setuid", "g-w", 04664, 0, 04644, 1);

	/* bare who is masked by umask; explicit who is not. */
	fail |= check("bare +w masked by umask 022", "+w", 0444, 022,
		0644, 1);
	fail |= check("a+w ignores umask", "a+w", 0444, 022, 0666, 1);
	fail |= check("bare = masked by umask 027", "=rwx", 0000, 027,
		0750, 1);

	/* malformed specs are rejected. */
	fail |= check("empty spec rejected", "", 0, 0, 0, 0);
	fail |= check("who without op rejected", "u", 0, 0, 0, 0);
	fail |= check("bad perm letter rejected", "u+q", 0, 0, 0, 0);
	fail |= check("trailing comma rejected", "u+x,", 0, 0, 0, 0);
	fail |= check("X perm not yet supported", "u+X", 0, 0, 0, 0);
	fail |= check("s perm not yet supported", "u+s", 0, 0, 0, 0);

	return fail;
}

int
main(argc, argv)
int argc;
char **argv;
{
	(void)argv;
	if (argc == 1)
		return selftest();
	return selftest();
}
