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

int
pish_err_write(s)
char *s;
{
	unsigned n;

	if (s == 0)
		return 0;
	n = (unsigned)strlen(s);
	if (pish_full_write(2, s, n) < 0) {
		pish_stderr_failed();
		return -1;
	}
	return 0;
}

static void
ewrite(s)
char *s;
{
	(void)pish_err_write(s);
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
