/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <time.h>

/*
 * ls -l time formatter, locale-free by construction.
 *
 * Output is exactly 12 visible characters plus a terminating NUL:
 *
 *     "Mmm dd HH:MM"   when mtime is within ~6 months of now
 *     "Mmm dd  YYYY"   otherwise (older or far future)
 *
 * The 6-month threshold is 15778476 seconds, matching GNU coreutils
 * and POSIX's "approximately six months" language; this keeps our
 * output diffable against system ls.  localtime is used per POSIX;
 * tests that assert exact output must pin TZ (e.g. TZ=UTC0).
 *
 * If localtime cannot decode the timestamp (returns NULL), or the
 * year falls outside the 1000-9999 range we can format in 4 chars,
 * the field is filled with question marks so callers never have to
 * special-case garbage and the column width remains stable.
 */

static char months[12][4] = {
	"Jan", "Feb", "Mar", "Apr", "May", "Jun",
	"Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
};

#define HALF_YEAR_SEC 15778476L

static void
fill_unknown(out)
char *out;
{
	int i;

	for (i = 0; i < 12; i++)
		out[i] = '?';
	out[12] = '\0';
}

/* Write a 2-digit zero-padded number at out[0..1].  v must be 0..99. */
static void
put2(out, v)
char *out;
int v;
{
	out[0] = (char)('0' + (v / 10) % 10);
	out[1] = (char)('0' + v % 10);
}

/* Write a 2-digit right-aligned, space-padded number at out[0..1]. */
static void
put2sp(out, v)
char *out;
int v;
{
	if (v < 10) {
		out[0] = ' ';
		out[1] = (char)('0' + v);
	} else {
		put2(out, v);
	}
}

/* Write a 4-digit year at out[0..3].  y must be 1000..9999. */
static void
put4(out, y)
char *out;
int y;
{
	out[0] = (char)('0' + (y / 1000) % 10);
	out[1] = (char)('0' + (y / 100) % 10);
	out[2] = (char)('0' + (y / 10) % 10);
	out[3] = (char)('0' + y % 10);
}

void
pish_fmt_ls_time(mtime, now, out)
long mtime;
long now;
char *out;
{
	time_t t;
	struct tm *tm;
	long delta;
	int year;
	int recent;

	t = (time_t)mtime;
	tm = localtime(&t);
	if (tm == 0) {
		fill_unknown(out);
		return;
	}

	year = tm->tm_year + 1900;
	if (year < 1000 || year > 9999) {
		fill_unknown(out);
		return;
	}

	out[0] = months[tm->tm_mon][0];
	out[1] = months[tm->tm_mon][1];
	out[2] = months[tm->tm_mon][2];
	out[3] = ' ';
	put2sp(out + 4, tm->tm_mday);
	out[6] = ' ';

	delta = now - mtime;
	if (delta < 0)
		delta = -delta;
	recent = (delta <= HALF_YEAR_SEC);

	if (recent) {
		put2(out + 7, tm->tm_hour);
		out[9] = ':';
		put2(out + 10, tm->tm_min);
	} else {
		out[7] = ' ';
		put4(out + 8, year);
	}
	out[12] = '\0';
}
