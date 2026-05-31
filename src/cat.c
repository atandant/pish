/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <fcntl.h>
#include <string.h>
#include <unistd.h>

/*
 * cat copies bytes without transformation.  Input failures are reported per
 * operand and do not prevent later operands from being processed.
 */

static int
copyfd(fd)
int fd;
{
	char buf[8192];
	int n;

	for (;;) {
		n = read(fd, buf, sizeof(buf));
		if (n < 0) {
			if (errno == EINTR)
				continue;
			return -1;
		}
		if (n == 0)
			return 0;
		if (pish_full_write(1, buf, n) < 0)
			return -2;
	}
}

static int
catfile(name)
char *name;
{
	int fd;
	int r;
	int status;

	if (strcmp(name, "-") == 0) {
		r = copyfd(0);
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
	r = copyfd(fd);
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
	int r;

	pish_init(argv[0]);

	dashdash = -1;
	for (i = 1; i < argc; i++) {
		if (strcmp(argv[i], "--") == 0)
		{
			dashdash = i;
			break;
		}
		if (argv[i][0] == '-' && argv[i][1] != '\0'
		    && strcmp(argv[i], "-") != 0) {
			pish_warn1("unknown option", argv[i]);
			return 2;
		}
	}

	i = 1;
	if (argc == 1 || (argc == 2 && dashdash == 1)) {
		r = copyfd(0);
		if (r == -1) {
			pish_warn_errno("read");
			return 1;
		}
		if (r == -2) {
			pish_warn_errno("write");
			return 1;
		}
		return 0;
	}

	status = 0;
	while (i < argc) {
		if (i == dashdash) {
			i++;
			continue;
		}
		r = catfile(argv[i]);
		if (r == 2)
			return 1;
		if (r != 0)
			status = 1;
		i++;
	}
	return status;
}
