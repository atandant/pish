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

/*
 * Permission class masks within the low octal digits.  Symbolic mode
 * arithmetic stays inside these 0777 bits; the setuid/setgid/sticky bits
 * (07000) are intentionally left untouched by symbolic clauses in this
 * baseline and may only be set through an octal mode.
 */
#define M_USR 0700
#define M_GRP 0070
#define M_OTH 0007
#define M_ALL 0777

/*
 * Expand a 3-bit rwx pattern (r=4, w=2, x=1) into full mode bits for each
 * permission class selected in whomask.
 */
static unsigned
expand_perm(pattern, whomask)
unsigned pattern;
unsigned whomask;
{
	unsigned bits;

	bits = 0;
	if (whomask & M_USR)
		bits |= pattern << 6;
	if (whomask & M_GRP)
		bits |= pattern << 3;
	if (whomask & M_OTH)
		bits |= pattern;
	return bits;
}

/*
 * Apply a symbolic mode list to base.  Grammar accepted here:
 *
 *     list   := clause ( ',' clause )*
 *     clause := [ugoa]* ( [+-=] [rwx]* )+
 *
 * The conditional-execute perm X, the special-bit letters s and t, and the
 * u/g/o class-copy perm form are not accepted yet; any other byte is a parse
 * error.  Per POSIX, when a clause omits the "who" list the operation targets
 * all classes but the affected bits are masked by the process umask; an
 * explicit "who" ignores the umask.
 */
static int
apply_symbolic(s, base, umask_val, out)
char *s;
unsigned base;
unsigned umask_val;
unsigned *out;
{
	unsigned mode;

	mode = base;
	for (;;) {
		unsigned whomask;
		int who_omitted;

		whomask = 0;
		who_omitted = 1;
		while (*s == 'u' || *s == 'g' || *s == 'o' || *s == 'a') {
			who_omitted = 0;
			if (*s == 'u')
				whomask |= M_USR;
			else if (*s == 'g')
				whomask |= M_GRP;
			else if (*s == 'o')
				whomask |= M_OTH;
			else
				whomask |= M_ALL;
			s++;
		}
		if (who_omitted)
			whomask = M_ALL;

		/* a clause must contain at least one operator */
		if (*s != '+' && *s != '-' && *s != '=')
			return -1;

		while (*s == '+' || *s == '-' || *s == '=') {
			int op;
			unsigned pattern;
			unsigned affected;
			unsigned clearmask;

			op = *s++;
			pattern = 0;
			while (*s == 'r' || *s == 'w' || *s == 'x') {
				if (*s == 'r')
					pattern |= 04;
				else if (*s == 'w')
					pattern |= 02;
				else
					pattern |= 01;
				s++;
			}

			if (who_omitted) {
				affected = expand_perm(pattern, M_ALL)
					& ~umask_val;
				clearmask = M_ALL;
			} else {
				affected = expand_perm(pattern, whomask);
				clearmask = whomask;
			}

			if (op == '+')
				mode |= affected;
			else if (op == '-')
				mode &= ~affected;
			else
				mode = (mode & ~clearmask) | affected;
		}

		if (*s == '\0')
			break;
		if (*s != ',')
			return -1;
		s++;
	}

	*out = mode;
	return 0;
}

/*
 * Resolve a chmod-style mode operand against a file's current permission
 * bits.  A leading octal digit selects the absolute octal form (base is
 * ignored); anything else is parsed as a symbolic list relative to base.
 * Returns 0 on success, -1 if the operand is malformed.
 */
int
pish_apply_mode(s, base, umask_val, out)
char *s;
unsigned base;
unsigned umask_val;
unsigned *out;
{
	if (s == 0 || *s == '\0')
		return -1;
	if (*s >= '0' && *s <= '7')
		return pish_parse_octal_mode(s, out);
	return apply_symbolic(s, base, umask_val, out);
}
