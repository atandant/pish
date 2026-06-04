/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * wc -- line, word, and byte counts.
 *
 * "Word" follows the traditional wc definition: a maximal run of non-space
 * bytes; space is space, tab, newline, CR, form feed, or vertical tab.
 * Partial read failures on one file do not skip the total line when multiple
 * operands are given, but a stdout write failure exits immediately.
 */

#include "pish.h"

#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

struct counts {
	unsigned long lines;
	unsigned long words;
	unsigned long bytes;
};

static int
is_space(c)
int c;
{
	return c == ' ' || c == '\t' || c == '\n' || c == '\r'
	    || c == '\f' || c == '\v';
}

static int
countfd(fd, c)
int fd;
struct counts *c;
{
	char buf[8192];
	int n;
	int i;
	int inword;
	unsigned char ch;

	inword = 0;
	for (;;) {
		n = read(fd, buf, sizeof(buf));
		if (n < 0) {
			if (errno == EINTR)
				continue;
			return -1;
		}
		if (n == 0)
			return 0;
		c->bytes += n;
		for (i = 0; i < n; i++) {
			ch = buf[i];
			if (ch == '\n')
				c->lines++;
			if (is_space(ch)) {
				inword = 0;
			} else if (!inword) {
				c->words++;
				inword = 1;
			}
		}
	}
}

static int
putnum(n)
unsigned long n;
{
	char buf[32];

	sprintf(buf, "%lu", n);
	return pish_full_write(1, buf, strlen(buf));
}

static int
put_counts(c, show_l, show_w, show_c, name)
struct counts *c;
int show_l;
int show_w;
int show_c;
char *name;
{
	int first;

	first = 1;
	if (show_l) {
		if (!first && pish_full_write(1, " ", 1) < 0)
			return -1;
		if (putnum(c->lines) < 0)
			return -1;
		first = 0;
	}
	if (show_w) {
		if (!first && pish_full_write(1, " ", 1) < 0)
			return -1;
		if (putnum(c->words) < 0)
			return -1;
		first = 0;
	}
	if (show_c) {
		if (!first && pish_full_write(1, " ", 1) < 0)
			return -1;
		if (putnum(c->bytes) < 0)
			return -1;
		first = 0;
	}
	if (name != 0) {
		if (!first && pish_full_write(1, " ", 1) < 0)
			return -1;
		if (pish_full_write(1, name, strlen(name)) < 0)
			return -1;
	}
	if (pish_full_write(1, "\n", 1) < 0)
		return -1;
	return 0;
}

static int
countfile(name, c)
char *name;
struct counts *c;
{
	int fd;
	int r;

	fd = open(name, O_RDONLY);
	if (fd < 0) {
		pish_warn_errno1("open", name);
		return -1;
	}
	r = countfd(fd, c);
	if (r < 0)
		pish_warn_errno1("read", name);
	if (close(fd) < 0 && r == 0) {
		pish_warn_errno1("close", name);
		r = -1;
	}
	return r;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int show_l;
	int show_w;
	int show_c;
	int status;
	int files;
	struct counts one;
	struct counts total;

	pish_init(argv[0]);
	show_l = show_w = show_c = 0;
	while ((c = pish_getopt(argc, argv, "lwc")) != -1) {
		if (c == 'l')
			show_l = 1;
		else if (c == 'w')
			show_w = 1;
		else if (c == 'c')
			show_c = 1;
		else {
			pish_warn("unknown option");
			return 2;
		}
	}
	if (!show_l && !show_w && !show_c)
		show_l = show_w = show_c = 1;

	total.lines = total.words = total.bytes = 0;
	status = 0;
	files = argc - pish_optind;
	if (files == 0) {
		one.lines = one.words = one.bytes = 0;
		if (countfd(0, &one) < 0) {
			pish_warn_errno("read");
			return 1;
		}
		if (put_counts(&one, show_l, show_w, show_c, 0) < 0) {
			pish_warn_errno("write");
			return 1;
		}
		return 0;
	}

	while (pish_optind < argc) {
		one.lines = one.words = one.bytes = 0;
		if (countfile(argv[pish_optind], &one) < 0) {
			status = 1;
		} else {
			total.lines += one.lines;
			total.words += one.words;
			total.bytes += one.bytes;
			if (put_counts(&one, show_l, show_w, show_c, argv[pish_optind]) < 0) {
				pish_warn_errno("write");
				return 1;
			}
		}
		pish_optind++;
	}
	if (files > 1) {
		if (put_counts(&total, show_l, show_w, show_c, "total") < 0) {
			pish_warn_errno("write");
			return 1;
		}
	}
	return status;
}
