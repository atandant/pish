/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <string.h>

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
