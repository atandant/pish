/* SPDX-License-Identifier: GPL-2.0-only */

#ifndef PISH_H
#define PISH_H

#include <stddef.h>

extern char *pish_progname;

void pish_init(char *argv0);

void pish_warn(char *s);
void pish_warn1(char *s, char *a);
void pish_warn_errno(char *s);
void pish_warn_errno1(char *s, char *a);

void pish_die(char *s);
void pish_die1(char *s, char *a);
void pish_die_errno(char *s);
void pish_die_errno1(char *s, char *a);

extern int pish_optind;
extern int pish_opterr;
extern char *pish_optarg;

int pish_getopt(int argc, char **argv, char *opts);

void *pish_xmalloc(size_t n);
void *pish_xrealloc(void *p, size_t n);
char *pish_xstrdup(char *s);

int pish_parse_long(char *s, long *out);
int pish_parse_ulong(char *s, unsigned long *out);

int pish_full_write(int fd, char *buf, unsigned n);

int pish_is_dot_or_dotdot(char *s);
int pish_parse_octal_mode(char *s, unsigned *out);

#endif
