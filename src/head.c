/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * head -- copy the first N lines (-n, default 10) or bytes (-c) of input.
 *
 * Line mode reads one byte at a time so a line count is exact without
 * buffering partial lines across read boundaries.  Byte mode uses an 8 KiB
 * buffer like pish_copy_fd.  Per-operand read/close failures set status 1
 * and continue; a stdout write failure returns immediately with status 1.
 */

#include "pish.h"

#include <errno.h>
#include <fcntl.h>
#include <string.h>
#include <unistd.h>

static int
head_lines_fd(fd, lines)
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
head_bytes_fd(fd, bytes)
int fd;
unsigned long bytes;
{
	char buf[8192];
	int n;
	unsigned want;

	while (bytes > 0) {
		want = sizeof(buf);
		if (bytes < (unsigned long)want)
			want = (unsigned)bytes;
		n = read(fd, buf, want);
		if (n < 0) {
			if (errno == EINTR)
				continue;
			return -1;
		}
		if (n == 0)
			return 0;
		if (pish_full_write(1, buf, n) < 0)
			return -2;
		bytes -= (unsigned long)n;
	}
	return 0;
}

static int
headfd(fd, count, bytes_mode)
int fd;
unsigned long count;
int bytes_mode;
{
	if (bytes_mode)
		return head_bytes_fd(fd, count);
	return head_lines_fd(fd, count);
}

static int
headfile(name, count, bytes_mode)
char *name;
unsigned long count;
int bytes_mode;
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
	r = headfd(fd, count, bytes_mode);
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
	int bytes_mode;
	unsigned long count;

	pish_init(argv[0]);
	count = 10;
	bytes_mode = 0;
	while ((c = pish_getopt(argc, argv, "c:n:")) != -1) {
		if (c == 'n') {
			if (pish_parse_ulong(pish_optarg, &count) < 0) {
				pish_warn1("invalid line count", pish_optarg);
				return 2;
			}
			bytes_mode = 0;
		} else if (c == 'c') {
			if (pish_parse_ulong(pish_optarg, &count) < 0) {
				pish_warn1("invalid byte count", pish_optarg);
				return 2;
			}
			bytes_mode = 1;
		} else {
			pish_warn("unknown option");
			return 2;
		}
	}

	if (pish_optind == argc) {
		r = headfd(0, count, bytes_mode);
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
		r = headfile(argv[pish_optind], count, bytes_mode);
		if (r == 2)
			return 1;
		if (r != 0)
			status = 1;
		pish_optind++;
	}
	return status;
}
