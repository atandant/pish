/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <sys/stat.h>

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	unsigned mode;
	int status;

	pish_init(argv[0]);
	mode = 0777;
	while ((c = pish_getopt(argc, argv, "m:")) != -1) {
		if (c == 'm') {
			if (pish_parse_octal_mode(pish_optarg, &mode) < 0) {
				pish_warn1("invalid mode", pish_optarg);
				return 2;
			}
		} else {
			pish_warn("unknown option");
			return 2;
		}
	}
	if (pish_optind == argc) {
		pish_warn("missing operand");
		return 2;
	}

	status = 0;
	while (pish_optind < argc) {
		if (mkdir(argv[pish_optind], mode) < 0) {
			pish_warn_errno1("mkdir", argv[pish_optind]);
			status = 1;
		}
		pish_optind++;
	}
	return status;
}
