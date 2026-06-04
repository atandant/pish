/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <sys/stat.h>

/*
 * ls -l mode column (this translation unit is named stat.c in the Makefile
 * object list; it does not wrap the stat(2) syscall).
 *
 * Formatters for the ls -l mode column.  Locale-free and byte-oriented
 * by construction.  The output for the 10-char mode string matches
 * historical BSD/SysV ls: type letter then three rwx triples, with the
 * setuid/setgid/sticky bits folded into the corresponding execute
 * positions ('s'/'S' for set-id, 't'/'T' for sticky).
 *
 * mode is taken as plain unsigned so the API does not pull
 * <sys/types.h> into pish.h; callers pass st.st_mode through the
 * narrowing conversion which is well-defined for the bits we use.
 */

int
pish_type_letter(mode)
unsigned mode;
{
	unsigned t;

	t = mode & S_IFMT;
	if (t == S_IFREG)
		return '-';
	if (t == S_IFDIR)
		return 'd';
#ifdef S_IFLNK
	if (t == S_IFLNK)
		return 'l';
#endif
	if (t == S_IFCHR)
		return 'c';
	if (t == S_IFBLK)
		return 'b';
#ifdef S_IFIFO
	if (t == S_IFIFO)
		return 'p';
#endif
#ifdef S_IFSOCK
	if (t == S_IFSOCK)
		return 's';
#endif
	return '?';
}

void
pish_fmt_mode(mode, out)
unsigned mode;
char *out;
{
	out[0] = (char)pish_type_letter(mode);

	out[1] = (mode & S_IRUSR) ? 'r' : '-';
	out[2] = (mode & S_IWUSR) ? 'w' : '-';
	if (mode & S_ISUID)
		out[3] = (mode & S_IXUSR) ? 's' : 'S';
	else
		out[3] = (mode & S_IXUSR) ? 'x' : '-';

	out[4] = (mode & S_IRGRP) ? 'r' : '-';
	out[5] = (mode & S_IWGRP) ? 'w' : '-';
	if (mode & S_ISGID)
		out[6] = (mode & S_IXGRP) ? 's' : 'S';
	else
		out[6] = (mode & S_IXGRP) ? 'x' : '-';

	out[7] = (mode & S_IROTH) ? 'r' : '-';
	out[8] = (mode & S_IWOTH) ? 'w' : '-';
	if (mode & S_ISVTX)
		out[9] = (mode & S_IXOTH) ? 't' : 'T';
	else
		out[9] = (mode & S_IXOTH) ? 'x' : '-';

	out[10] = '\0';
}
