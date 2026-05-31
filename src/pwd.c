/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <unistd.h>

/*
 * pwd validates logical PWD by comparing it with ".".  Logical mode falls
 * back to physical getcwd output when PWD is unusable.
 */

static int
valid_pwd(pwd)
char *pwd;
{
	struct stat a;
	struct stat b;

	if (pwd == 0 || pwd[0] == '\0' || pwd[0] != '/')
		return 0;
	if (stat(pwd, &a) < 0)
		return 0;
	if (stat(".", &b) < 0)
		return 0;
	if (a.st_dev != b.st_dev || a.st_ino != b.st_ino)
		return 0;
	return 1;
}

static char *
physical_pwd()
{
	size_t n;
	char *buf;

	n = 256;
	buf = pish_xmalloc(n);
	for (;;) {
		errno = 0;
		if (getcwd(buf, n) != 0)
			return buf;
		if (errno != ERANGE) {
			free(buf);
			return 0;
		}
		/*
		 * Guard the doubling so an enormous cwd cannot wrap n to
		 * zero and loop allocating one-byte buffers forever.
		 */
		if (n > (size_t)-1 / 2) {
			free(buf);
			errno = ENAMETOOLONG;
			return 0;
		}
		n *= 2;
		buf = pish_xrealloc(buf, n);
	}
}

static int
print_pwd(s)
char *s;
{
	if (pish_full_write(1, s, strlen(s)) < 0)
		return -1;
	if (pish_full_write(1, "\n", 1) < 0)
		return -1;
	return 0;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int logical;
	char *pwd;
	char *out;

	pish_init(argv[0]);
	logical = 1;

	while ((c = pish_getopt(argc, argv, "LP")) != -1) {
		if (c == 'L')
			logical = 1;
		else if (c == 'P')
			logical = 0;
		else {
			pish_warn("unknown option");
			return 2;
		}
	}

	if (pish_optind != argc) {
		pish_warn1("extra operand", argv[pish_optind]);
		return 2;
	}

	pwd = getenv("PWD");
	if (logical && valid_pwd(pwd)) {
		if (print_pwd(pwd) < 0) {
			pish_warn_errno("write");
			return 1;
		}
		return 0;
	}

	out = physical_pwd();
	if (out == 0) {
		pish_warn_errno("getcwd");
		return 1;
	}
	if (print_pwd(out) < 0) {
		pish_warn_errno("write");
		free(out);
		return 1;
	}
	free(out);
	return 0;
}
