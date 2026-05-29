/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <string.h>

int pish_optind = 1;
int pish_opterr = 1;
char *pish_optarg = 0;

static char *next = 0;

int
pish_getopt(argc, argv, opts)
int argc;
char **argv;
char *opts;
{
	char c;
	char *p;

	pish_optarg = 0;

	if (next == 0 || *next == '\0') {
		if (pish_optind >= argc)
			return -1;
		if (argv[pish_optind][0] != '-' || argv[pish_optind][1] == '\0')
			return -1;
		if (argv[pish_optind][1] == '-' && argv[pish_optind][2] == '\0') {
			pish_optind++;
			return -1;
		}
		next = argv[pish_optind] + 1;
	}

	c = *next++;
	p = strchr(opts, c);
	if (p == 0 || c == ':') {
		if (*next == '\0')
			pish_optind++;
		return '?';
	}

	if (p[1] == ':') {
		if (*next != '\0') {
			pish_optarg = next;
			pish_optind++;
			next = 0;
		} else if (pish_optind + 1 < argc) {
			pish_optind++;
			pish_optarg = argv[pish_optind];
			pish_optind++;
			next = 0;
		} else {
			pish_optind++;
			next = 0;
			return '?';
		}
	} else if (*next == '\0') {
		pish_optind++;
		next = 0;
	}

	return c;
}
