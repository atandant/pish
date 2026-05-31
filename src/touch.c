/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <fcntl.h>
#include <unistd.h>
#include <utime.h>

/*
 * O_NONBLOCK is requested when opening so that touching an existing FIFO
 * (or any open-blocking device) returns ENXIO or proceeds immediately
 * instead of hanging the utility.  Without it an unprivileged user can
 * plant a FIFO at a predictable touch target and stall a service.  The
 * flag is irrelevant for the regular-file case and is not used for
 * writing, only for the create-or-open step before utime(2).
 */

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int fd;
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
		fd = open(argv[pish_optind],
		    O_WRONLY | O_CREAT | O_NONBLOCK, 0666);
		if (fd < 0) {
			pish_warn_errno1("open", argv[pish_optind]);
			status = 1;
			pish_optind++;
			continue;
		}
		if (close(fd) < 0) {
			pish_warn_errno1("close", argv[pish_optind]);
			status = 1;
			pish_optind++;
			continue;
		}
		if (utime(argv[pish_optind], 0) < 0) {
			pish_warn_errno1("utime", argv[pish_optind]);
			status = 1;
		}
		pish_optind++;
	}
	return status;
}
