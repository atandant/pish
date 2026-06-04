/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <fcntl.h>
#include <string.h>
#include <unistd.h>

/*
 * cat -- concatenate inputs to stdout.
 *
 * Does not use pish_getopt: POSIX allows -u as a no-op and cat must treat
 * every operand literally except an exact "--" that ends option scanning.
 * Unknown -foo options are usage errors (exit 2).  A lone "-" operand reads
 * stdin; with no operands, stdin is copied once.
 *
 * Input failures are reported per operand and do not stop later operands.
 * Write failures exit 1 immediately (no success after a broken stdout).
 * Byte copying is pish_copy_fd(); see lib/io.c for return codes.
 */

static int
catfile(name)
char *name;
{
	int fd;
	int r;
	int status;

	if (strcmp(name, "-") == 0) {
		r = pish_copy_fd(0, 1);
		if (r == -1) {
			pish_warn_errno1("read", name);
			return 1;
		}
		if (r == -2) {
			pish_warn_errno("write");
			return 2;
		}
		return 0;
	}

	fd = open(name, O_RDONLY);
	if (fd < 0) {
		pish_warn_errno1("open", name);
		return 1;
	}

	status = 0;
	r = pish_copy_fd(fd, 1);
	if (r == -1) {
		pish_warn_errno1("read", name);
		status = 1;
	} else if (r == -2) {
		pish_warn_errno("write");
		status = 2;
	}
	if (close(fd) < 0) {
		pish_warn_errno1("close", name);
		if (status == 0)
			status = 1;
	}
	return status;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int i;
	int dashdash;
	int status;
	int input_seen;
	int r;

	pish_init(argv[0]);

	dashdash = -1;
	for (i = 1; i < argc; i++) {
		if (strcmp(argv[i], "--") == 0)
		{
			dashdash = i;
			break;
		}
		if (strcmp(argv[i], "-u") == 0)
			continue;
		if (argv[i][0] == '-' && argv[i][1] != '\0'
		    && strcmp(argv[i], "-") != 0) {
			pish_warn1("unknown option", argv[i]);
			return 2;
		}
	}

	status = 0;
	input_seen = 0;
	i = 1;
	while (i < argc) {
		if (i == dashdash ||
		    (strcmp(argv[i], "-u") == 0 && (dashdash < 0 || i < dashdash))) {
			i++;
			continue;
		}
		input_seen = 1;
		r = catfile(argv[i]);
		if (r == 2)
			return 1;
		if (r != 0)
			status = 1;
		i++;
	}
	if (!input_seen) {
		r = pish_copy_fd(0, 1);
		if (r == -1) {
			pish_warn_errno("read");
			return 1;
		}
		if (r == -2) {
			pish_warn_errno("write");
			return 1;
		}
	}
	return status;
}
