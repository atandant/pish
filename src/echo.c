/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <string.h>

/*
 * echo has no normal option parsing.  Only an exact first "-n" suppresses
 * the trailing newline; escapes and GNU/XSI option behavior are literal.
 */
int
main(argc, argv)
int argc;
char **argv;
{
	int i;
	int newline;

	pish_init(argv[0]);
	newline = 1;
	i = 1;

	if (i < argc && strcmp(argv[i], "-n") == 0) {
		newline = 0;
		i++;
	}

	while (i < argc) {
		if (pish_full_write(1, argv[i], strlen(argv[i])) < 0)
			return 1;
		i++;
		if (i < argc) {
			if (pish_full_write(1, " ", 1) < 0)
				return 1;
		}
	}

	if (newline) {
		if (pish_full_write(1, "\n", 1) < 0)
			return 1;
	}
	return 0;
}
