/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

static void
ewrite(s)
char *s;
{
	if (s != 0)
		(void)write(2, s, strlen(s));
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
