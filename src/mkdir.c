/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <sys/stat.h>

/*
 * POSIX mkdir -m specifies the final mode bits exactly, bypassing the
 * process umask.  mkdir(2) always masks with umask, so when -m is given
 * we follow up with chmod(2) on the new directory to enforce the
 * requested mode.  Without this step "mkdir -m 0777 d" silently produces
 * 0777 & ~umask, which is the wrong direction for the security-sensitive
 * cases (a script setting a deliberately permissive or deliberately
 * restrictive mode cannot rely on the result).
 */

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int mode_set;
	unsigned mode;
	int status;

	pish_init(argv[0]);
	mode = 0777;
	mode_set = 0;
	while ((c = pish_getopt(argc, argv, "m:")) != -1) {
		if (c == 'm') {
			if (pish_parse_octal_mode(pish_optarg, &mode) < 0) {
				pish_warn1("invalid mode", pish_optarg);
				return 2;
			}
			mode_set = 1;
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
		} else if (mode_set) {
			if (chmod(argv[pish_optind], mode) < 0) {
				pish_warn_errno1("chmod", argv[pish_optind]);
				status = 1;
			}
		}
		pish_optind++;
	}
	return status;
}
