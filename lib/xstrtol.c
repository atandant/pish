/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <limits.h>

/*
 * Strict decimal parsers for command options (head -n, wc has no numeric
 * options).  Rejects empty strings, non-digits, and overflow.  pish_parse_long
 * accepts a leading minus; pish_parse_ulong does not accept '+' or '-'.
 * There is no strtol-style base detection or trailing junk tolerance.
 */

static int
digit(c)
int c;
{
	if (c < '0' || c > '9')
		return -1;
	return c - '0';
}

int
pish_parse_long(s, out)
char *s;
long *out;
{
	int neg;
	int d;
	unsigned long v;
	unsigned long limit;

	if (s == 0 || *s == '\0')
		return -1;

	neg = 0;
	if (*s == '-') {
		neg = 1;
		s++;
		if (*s == '\0')
			return -1;
	}

	limit = (unsigned long)LONG_MAX;
	if (neg)
		limit++;

	v = 0;
	while (*s != '\0') {
		d = digit(*s);
		if (d < 0)
			return -1;
		if (v > (limit - d) / 10)
			return -1;
		v = v * 10 + d;
		s++;
	}

	if (neg) {
		if (v == (unsigned long)LONG_MAX + 1)
			*out = LONG_MIN;
		else
			*out = -(long)v;
	} else {
		*out = (long)v;
	}
	return 0;
}

int
pish_parse_ulong(s, out)
char *s;
unsigned long *out;
{
	int d;
	unsigned long v;

	if (s == 0 || *s == '\0')
		return -1;

	v = 0;
	while (*s != '\0') {
		d = digit(*s);
		if (d < 0)
			return -1;
		if (v > (ULONG_MAX - d) / 10)
			return -1;
		v = v * 10 + d;
		s++;
	}

	*out = v;
	return 0;
}
