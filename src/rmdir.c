/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <unistd.h>

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int status;

	pish_init(argv[0]);
	while ((c = pish_getopt(argc, argv, "")) != -1) {
		pish_warn("unknown option");
		return 2;
	}
	if (pish_optind == argc) {
		pish_warn("missing operand");
		return 2;
	}
	status = 0;
	while (pish_optind < argc) {
		if (rmdir(argv[pish_optind]) < 0) {
			pish_warn_errno1("rmdir", argv[pish_optind]);
			status = 1;
		}
		pish_optind++;
	}
	return status;
}
