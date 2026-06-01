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
#include <string.h>
#include <sys/stat.h>

static int
check_fmt(desc, mode, want)
char *desc;
unsigned mode;
char *want;
{
	char out[11];

	pish_fmt_mode(mode, out);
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
	fail |= check_fmt("fmt mode regular executable", S_IFREG | 0755, "-rwxr-xr-x");
	fail |= check_fmt("fmt mode directory private", S_IFDIR | 0700, "drwx------");
	fail |= check_fmt("fmt mode setuid executable", S_IFREG | S_ISUID | 0755, "-rwsr-xr-x");
	fail |= check_fmt("fmt mode sticky without execute", S_IFDIR | S_ISVTX | 0666, "drw-rw-rwT");
	return fail;
}

int
main(argc, argv)
int argc;
char **argv;
{
	char out[11];
	unsigned long m;
	char *end;

	if (argc == 1)
		return selftest();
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
