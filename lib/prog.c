/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

char *pish_progname = "pish";

void
pish_init(argv0)
char *argv0;
{
	char *p;

	if (argv0 == 0 || argv0[0] == '\0') {
		pish_progname = "pish";
		return;
	}

	p = argv0;
	while (*argv0 != '\0') {
		if (*argv0 == '/')
			p = argv0 + 1;
		argv0++;
	}
	if (*p == '\0')
		pish_progname = "pish";
	else
		pish_progname = p;
}
