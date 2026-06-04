/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * stderr diagnostics and fatal exits.  All stderr output goes through
 * ewrite(), which records write failures for the prog.c atexit hook.
 */

#include "pish.h"

#include <errno.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

/*
 * Write a string to stderr, retrying on EINTR.  Any other failure
 * is recorded via pish_stderr_failed() so that the process exit
 * status reflects the lost diagnostic even if the caller would
 * otherwise return success.  We deliberately do not propagate the
 * error to the caller: diagnostic helpers must remain easy to use.
 */
static void
ewrite(s)
char *s;
{
	int n;
	int r;

	if (s == 0)
		return;
	n = (int)strlen(s);
	while (n > 0) {
		r = write(2, s, n);
		if (r < 0) {
			if (errno == EINTR)
				continue;
			pish_stderr_failed();
			return;
		}
		if (r == 0) {
			pish_stderr_failed();
			return;
		}
		s += r;
		n -= r;
	}
}

void
pish_warn(s)
char *s;
{
	ewrite(pish_progname);
	ewrite(": ");
	ewrite(s);
	ewrite("\n");
}

void
pish_warn1(s, a)
char *s;
char *a;
{
	ewrite(pish_progname);
	ewrite(": ");
	ewrite(a);
	ewrite(": ");
	ewrite(s);
	ewrite("\n");
}

void
pish_warn_errno(s)
char *s;
{
	int e;

	e = errno;
	ewrite(pish_progname);
	ewrite(": ");
	ewrite(s);
	ewrite(": ");
	ewrite(strerror(e));
	ewrite("\n");
}

void
pish_warn_errno1(s, a)
char *s;
char *a;
{
	int e;

	e = errno;
	ewrite(pish_progname);
	ewrite(": ");
	ewrite(a);
	ewrite(": ");
	ewrite(s);
	ewrite(": ");
	ewrite(strerror(e));
	ewrite("\n");
}

void
pish_die(s)
char *s;
{
	pish_warn(s);
	exit(1);
}

void
pish_die1(s, a)
char *s;
char *a;
{
	pish_warn1(s, a);
	exit(1);
}

void
pish_die_errno(s)
char *s;
{
	pish_warn_errno(s);
	exit(1);
}

void
pish_die_errno1(s, a)
char *s;
char *a;
{
	pish_warn_errno1(s, a);
	exit(1);
}
