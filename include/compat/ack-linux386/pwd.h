/* SPDX-License-Identifier: GPL-2.0-only */

#ifndef PISH_PWD_H
#define PISH_PWD_H

#include <sys/types.h>

struct passwd {
	char *pw_name;
	uid_t pw_uid;
};

struct passwd *getpwuid(uid_t uid);

#endif
