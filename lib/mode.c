/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

int
pish_parse_octal_mode(s, out)
char *s;
unsigned *out;
{
	unsigned v;

	if (s == 0 || *s == '\0')
		return -1;

	/*
	 * Accept and skip an optional run of leading zeros.  POSIX
	 * mkdir -m and the universal chmod idiom both spell modes as
	 * "0755", which must parse identically to "755".  At least one
	 * digit must remain after the skip, so a bare "0" still parses
	 * as zero.
	 */
	while (*s == '0' && s[1] != '\0')
		s++;

	v = 0;
	while (*s != '\0') {
		if (*s < '0' || *s > '7')
			return -1;
		if (v > 07777)
			return -1;
		v = (v << 3) + (*s - '0');
		s++;
	}
	if (v > 07777)
		return -1;
	*out = v;
	return 0;
}
