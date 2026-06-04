/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <fcntl.h>
#include <unistd.h>
#include <utime.h>

/*
 * Existing operands are timestamped with utime(2) directly.  That lets the
 * kernel apply the correct effective-uid/root/write-permission rules and
 * also works for directories and other non-regular files.  Only ENOENT
 * falls through to create the file.
 *
 * O_NONBLOCK is requested during the create path so that a race against a
 * FIFO (or any open-blocking device) returns ENXIO or proceeds immediately
 * instead of hanging the utility.
 */

static int
touch_one(name, no_create)
char *name;
int no_create;
{
	int fd;
	int e;

	if (utime(name, 0) == 0)
		return 0;
	e = errno;
	if (e != ENOENT) {
		errno = e;
		pish_warn_errno1("utime", name);
		return 1;
	}
	/* -c suppresses the normal missing-file create path only. */
	if (no_create)
		return 0;

	fd = open(name, O_WRONLY | O_CREAT | O_NONBLOCK, 0666);
	if (fd < 0) {
		pish_warn_errno1("open", name);
		return 1;
	}
	if (close(fd) < 0) {
		pish_warn_errno1("close", name);
		return 1;
	}
	if (utime(name, 0) < 0) {
		pish_warn_errno1("utime", name);
		return 1;
	}
	return 0;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int no_create;
	int status;

	pish_init(argv[0]);
	no_create = 0;
	while ((c = pish_getopt(argc, argv, "c")) != -1) {
		if (c == 'c')
			no_create = 1;
		else {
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
		if (touch_one(argv[pish_optind], no_create) != 0)
			status = 1;
		pish_optind++;
	}
	return status;
}
