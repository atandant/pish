/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <sys/types.h>
#include <sys/stat.h>

/*
 * chmod -- change file permission bits.
 *
 * The mode operand is octal (absolute) or symbolic relative to each file's
 * current permission bits.  Symbolic clauses that omit the "who" list apply
 * the process umask per POSIX; the umask is read once at startup.
 *
 * Each operand is stat()ed only to obtain its current permission bits as the
 * base for symbolic arithmetic.  That stat result is never used to pre-judge
 * whether chmod(2) is permitted: doing so would be a time-of-check/time-of-use
 * race, and the kernel is the authority on permission.
 *
 * Options are parsed by hand rather than with pish_getopt because a symbolic
 * mode may legitimately begin with '-' (for example "chmod -w file"), which a
 * getopt scan would mistake for an option.  A leading "--" explicitly ends the
 * (currently empty) option list.  Recursive -R is not supported in this
 * baseline.
 */

static int
chmod_one(spec, name, umask_val)
char *spec;
char *name;
unsigned umask_val;
{
	struct stat st;
	unsigned newmode;

	if (stat(name, &st) < 0) {
		pish_warn_errno1("stat", name);
		return 1;
	}
	/* spec validity was checked once up front, so this cannot fail here. */
	(void)pish_apply_mode(spec, (unsigned)st.st_mode & 07777, umask_val,
		&newmode);
	if (chmod(name, newmode) < 0) {
		pish_warn_errno1("chmod", name);
		return 1;
	}
	return 0;
}

int
main(argc, argv)
int argc;
char **argv;
{
	int i;
	char *spec;
	unsigned umask_val;
	unsigned dummy;
	int status;

	pish_init(argv[0]);

	i = 1;
	if (i < argc && argv[i][0] == '-' && argv[i][1] == '-'
			&& argv[i][2] == '\0')
		i++;

	if (i >= argc) {
		pish_warn("missing operand");
		return 2;
	}
	spec = argv[i];
	i++;
	if (i >= argc) {
		pish_warn("missing operand");
		return 2;
	}

	/* Read and restore the process umask for symbolic bare-who clauses. */
	umask_val = (unsigned)umask(0);
	(void)umask(umask_val);

	/* An invalid mode operand is a usage error; reject it before any file. */
	if (pish_apply_mode(spec, 0, umask_val, &dummy) < 0) {
		pish_warn1("invalid mode", spec);
		return 2;
	}

	status = 0;
	while (i < argc) {
		if (chmod_one(spec, argv[i], umask_val) != 0)
			status = 1;
		i++;
	}
	return status;
}
