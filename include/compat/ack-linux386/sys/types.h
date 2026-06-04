/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * ACK linux386 sys/types.h: ACK's libc header omits uid_t and gid_t.
 * This shadow header keeps ACK's existing typedefs and adds the ids
 * pish uses for pwd.h, grp.h, and idname.c.
 */

#ifndef _SYS_TYPES_H
#define _SYS_TYPES_H

typedef int pid_t;
typedef int mode_t;
typedef long suseconds_t;
typedef long time_t;
typedef unsigned short uid_t;
typedef unsigned short gid_t;

#endif
