/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <fcntl.h>
#include <string.h>
#include <unistd.h>

static int
headfd(fd, lines)
int fd;
unsigned long lines;
{
	char ch;
	int n;
	unsigned long seen;

	if (lines == 0)
		return 0;
	seen = 0;
	for (;;) {
		n = read(fd, &ch, 1);
		if (n < 0) {
			if (errno == EINTR)
				continue;
			return -1;
		}
		if (n == 0)
			return 0;
		if (pish_full_write(1, &ch, 1) < 0)
			return -2;
		if (ch == '\n') {
			seen++;
			if (seen >= lines)
				return 0;
		}
	}
}

static int
headfile(name, lines)
char *name;
unsigned long lines;
{
	int fd;
	int r;
	int status;

	fd = open(name, O_RDONLY);
	if (fd < 0) {
		pish_warn_errno1("open", name);
		return 1;
	}
	status = 0;
	r = headfd(fd, lines);
	if (r == -1) {
		pish_warn_errno1("read", name);
		status = 1;
	} else if (r == -2) {
		pish_warn_errno("write");
		status = 2;
	}
	if (close(fd) < 0 && status == 0) {
		pish_warn_errno1("close", name);
		status = 1;
	}
	return status;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int r;
	int status;
	unsigned long lines;

	pish_init(argv[0]);
	lines = 10;
	while ((c = pish_getopt(argc, argv, "n:")) != -1) {
		if (c == 'n') {
			if (pish_parse_ulong(pish_optarg, &lines) < 0) {
				pish_warn1("invalid line count", pish_optarg);
				return 2;
			}
		} else {
			pish_warn("unknown option");
			return 2;
		}
	}

	if (pish_optind == argc) {
		r = headfd(0, lines);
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
	while (pish_optind < argc) {
		r = headfile(argv[pish_optind], lines);
		if (r == 2)
			return 1;
		if (r != 0)
			status = 1;
		pish_optind++;
	}
	return status;
}
