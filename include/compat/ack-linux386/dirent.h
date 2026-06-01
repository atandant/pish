/* SPDX-License-Identifier: GPL-2.0-only */

#ifndef PISH_DIRENT_H
#define PISH_DIRENT_H

/*
 * ACK linux386 does not provide <dirent.h>.  pish only assumes the
 * POSIX directory iteration surface declared here: DIR, struct dirent,
 * opendir(), readdir(), and closedir().  Only d_name is portable to
 * callers; do not add dependencies on other struct dirent members.
 */

#define PISH_NAME_MAX 255

typedef struct pish_compat_DIR DIR;

struct dirent {
	char d_name[PISH_NAME_MAX + 1];
};

DIR *opendir(const char *path);
struct dirent *readdir(DIR *dir);
int closedir(DIR *dir);

#endif
