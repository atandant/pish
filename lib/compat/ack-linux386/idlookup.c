/* SPDX-License-Identifier: GPL-2.0-only */

#include <grp.h>
#include <pwd.h>

struct passwd *
getpwuid(uid)
uid_t uid;
{
	(void)uid;
	return 0;
}

struct group *
getgrgid(gid)
gid_t gid;
{
	(void)gid;
	return 0;
}
