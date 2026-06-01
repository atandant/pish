/* SPDX-License-Identifier: GPL-2.0-only */

#ifndef PISH_PWD_H
#define PISH_PWD_H

typedef unsigned uid_t;

struct passwd {
	char *pw_name;
	uid_t pw_uid;
};

struct passwd *getpwuid(uid_t uid);

#endif
