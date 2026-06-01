/* SPDX-License-Identifier: GPL-2.0-only */

#ifndef PISH_UTIME_H
#define PISH_UTIME_H

#include <sys/types.h>

struct utimbuf {
	time_t actime;
	time_t modtime;
};

int utime(const char *path, const struct utimbuf *times);

#endif
