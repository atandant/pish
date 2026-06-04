/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <string.h>

/*
 * Basename-only test for "." and "..".  Used by rm and ls to refuse paths
 * that would escape a directory or remove the current/parent entry by name.
 * Does not normalize paths: rm . and rm ./. are both caught when the operand
 * string is exactly "." or "..".
 */

int
pish_is_dot_or_dotdot(s)
char *s;
{
	if (s == 0)
		return 0;
	if (strcmp(s, ".") == 0)
		return 1;
	if (strcmp(s, "..") == 0)
		return 1;
	return 0;
}

int
pish_err_write_sqquoted(s)
char *s;
{
	char *p;
	char one[2];

	if (s == 0)
		return 0;
	one[1] = '\0';
	for (p = s; *p != '\0'; p++) {
		if (*p == '\'') {
			if (pish_err_write("'\\''") < 0)
				return -1;
		} else {
			one[0] = *p;
			if (pish_err_write(one) < 0)
				return -1;
		}
	}
	return 0;
}
