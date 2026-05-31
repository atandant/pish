/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <stddef.h>
#include <stdlib.h>
#include <string.h>

/*
 * Allocation helpers use size_t for the byte count so that callers may
 * pass sizeof()-derived expressions without a narrowing conversion.  An
 * unsigned int prototype would silently truncate large requests on LP64
 * systems and turn a CWE-190 overflow into an undersized buffer.
 */

void *
pish_xmalloc(n)
size_t n;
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
size_t n;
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
	size_t n;

	n = strlen(s) + 1;
	p = pish_xmalloc(n);
	memcpy(p, s, n);
	return p;
}
