/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * Helper for tests/16-lib-fmt-time.sh.
 *
 * Usage: t_fmt_time <mtime> <now>
 *
 * Both arguments are decimal seconds-since-epoch.  Prints the formatted
 * 12-character ls -l time field followed by a newline, then a single
 * '|' so trailing-space loss is visible in test diffs.
 *
 * Tests must run with TZ=UTC0 (or any pinned zone) to get deterministic
 * output.
 */

#include "pish.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int
check_time(desc, mtime, now, want)
char *desc;
long mtime;
long now;
char *want;
{
	char out[13];

	pish_fmt_ls_time(mtime, now, out);
	if (strcmp(out, want) == 0) {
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
	fail |= check_time("fmt time recent", 0L, 0L, "Jan  1 00:00");
	fail |= check_time("fmt time old", 0L, 31536000L, "Jan  1  1970");
	fail |= check_time("fmt time far future", 31536000L, 0L, "Jan  1  1971");
	return fail;
}

int
main(argc, argv)
int argc;
char **argv;
{
	char out[13];
	long mtime;
	long now;

	if (argc == 1)
		return selftest();
	if (argc != 3) {
		printf("err\n");
		return 0;
	}
	mtime = atol(argv[1]);
	now = atol(argv[2]);
	pish_fmt_ls_time(mtime, now, out);
	printf("%s|\n", out);
	return 0;
}
