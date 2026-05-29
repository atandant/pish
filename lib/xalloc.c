/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <stdlib.h>
#include <string.h>

void *
pish_xmalloc(n)
unsigned n;
{
	void *p;

	if (n == 0)
		n = 1;
	p = malloc(n);
	if (p == 0)
		pish_die("out of memory");
	return p;
}

void *
pish_xrealloc(p, n)
void *p;
unsigned n;
{
	void *q;

	if (n == 0)
		n = 1;
	q = realloc(p, n);
	if (q == 0)
		pish_die("out of memory");
	return q;
}

char *
pish_xstrdup(s)
char *s;
{
	char *p;
	unsigned n;

	n = strlen(s) + 1;
	p = pish_xmalloc(n);
	memcpy(p, s, n);
	return p;
}
