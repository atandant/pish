/* SPDX-License-Identifier: GPL-2.0-only */

#ifndef PISH_GRP_H
#define PISH_GRP_H

#include <sys/types.h>

struct group {
	char *gr_name;
	gid_t gr_gid;
};

struct group *getgrgid(gid_t gid);

#endif
