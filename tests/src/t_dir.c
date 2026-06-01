/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * Helper for tests/17-lib-dir.sh.
 *
 * Usage: t_dir <path>
 *
 * Lists the directory using the pish_dir_* API.  Sorts entries via a
 * naive insertion sort so output is deterministic (qsort is fine, but
 * this keeps the helper self-contained and avoids pulling new headers).
 * On open failure prints "open: <errno>\n" and exits 1.  On readdir
 * failure prints entries collected so far followed by "err: <errno>\n"
 * and exits 1.  Otherwise prints one name per line and exits 0.
 */

#include "pish.h"

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_ENT 256

int
main(argc, argv)
int argc;
char **argv;
{
	struct pish_dir *d;
	char *name;
	int err;
	int i;
	int j;
	int n;
	char *names[MAX_ENT];
	char *tmp;

	if (argc != 2) {
		fprintf(stderr, "usage: t_dir <path>\n");
		return 2;
	}

	d = pish_dir_open(argv[1]);
	if (d == 0) {
		printf("open: error\n");
		return 1;
	}

	n = 0;
	while ((name = pish_dir_next(d)) != 0) {
		if (n >= MAX_ENT)
			break;
		names[n] = pish_xstrdup(name);
		n++;
	}
	err = pish_dir_error(d);

	/* insertion sort */
	for (i = 1; i < n; i++) {
		for (j = i; j > 0 && strcmp(names[j - 1], names[j]) > 0; j--) {
			tmp = names[j - 1];
			names[j - 1] = names[j];
			names[j] = tmp;
		}
	}

	for (i = 0; i < n; i++)
		printf("%s\n", names[i]);

	pish_dir_close(d);

	if (err != 0) {
		printf("err\n");
		return 1;
	}
	return 0;
}
