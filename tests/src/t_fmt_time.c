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

int
main(argc, argv)
int argc;
char **argv;
{
	char out[13];
	long mtime;
	long now;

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
