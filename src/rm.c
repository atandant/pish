/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <sys/stat.h>
#include <unistd.h>

#ifndef S_ISDIR
#define S_ISDIR(m) (((m) & S_IFMT) == S_IFDIR)
#endif

#define RM_LINE_MAX 4096

/*
 * rm -- unlink files only (no -r).
 *
 * Refuses "." and ".." by operand string.  Directories are detected after
 * unlink fails: we stat() the path to emit "is a directory" instead of a
 * generic unlink error.  -f ignores ENOENT only; other errors are reported.
 *
 * -i uses pish_err_write, pish_err_write_sqquoted, and pish_read_line for
 * prompts and answers.  -f and -i exclude each other; the last flag wins.
 */

static int
write_prompt(name)
char *name;
{
	if (pish_err_write(pish_progname) < 0)
		return -1;
	if (pish_err_write(": remove '") < 0)
		return -1;
	if (pish_err_write_sqquoted(name) < 0)
		return -1;
	if (pish_err_write("'? ") < 0)
		return -1;
	return 0;
}

static int
affirmative_line(buf)
char *buf;
{
	char *p;

	p = buf;
	while (*p == ' ' || *p == '\t')
		p++;
	if (*p == 'y' || *p == 'Y')
		return 1;
	return 0;
}

static int
confirm_remove(name)
char *name;
{
	char line[RM_LINE_MAX];
	int overlong;

	write_prompt(name);
	if (pish_read_line(0, line, sizeof(line), &overlong) < 0)
		return 0;
	if (overlong)
		return 0;
	return affirmative_line(line);
}

static int
is_dir(name)
char *name;
{
	struct stat st;

	if (stat(name, &st) < 0)
		return 0;
	if (S_ISDIR(st.st_mode))
		return 1;
	return 0;
}

static int
remove_one(name, force, interactive)
char *name;
int force;
int interactive;
{
	int e;

	if (pish_is_dot_or_dotdot(name)) {
		pish_warn1("refusing to remove", name);
		return 1;
	}

	if (interactive && !confirm_remove(name))
		return 0;

	if (unlink(name) == 0)
		return 0;

	e = errno;
	if (force && e == ENOENT)
		return 0;

	errno = e;
	if (is_dir(name)) {
		pish_warn1("is a directory", name);
		return 1;
	}

	errno = e;
	pish_warn_errno1("remove", name);
	return 1;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int force;
	int interactive;
	int status;

	pish_init(argv[0]);
	force = 0;
	interactive = 0;
	while ((c = pish_getopt(argc, argv, "fi")) != -1) {
		if (c == 'f') {
			force = 1;
			interactive = 0;
		} else if (c == 'i') {
			interactive = 1;
			force = 0;
		} else {
			pish_warn("unknown option");
			return 2;
		}
	}

	if (pish_optind == argc) {
		if (force)
			return 0;
		pish_warn("missing operand");
		return 2;
	}

	status = 0;
	while (pish_optind < argc) {
		if (remove_one(argv[pish_optind], force, interactive) != 0)
			status = 1;
		pish_optind++;
	}
	return status;
}
