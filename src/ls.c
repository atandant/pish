/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <stddef.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>

#ifndef S_ISDIR
#define S_ISDIR(m) (((m) & S_IFMT) == S_IFDIR)
#endif

#define LS_OK 0
#define LS_FAIL 1
#define LS_WRITE 2

struct namev {
	char **v;
	size_t n;
	size_t cap;
};

static void
namev_add(a, s, dup)
struct namev *a;
char *s;
int dup;
{
	size_t ncap;

	if (a->n == a->cap) {
		ncap = a->cap == 0 ? 8 : a->cap * 2;
		if (ncap < a->cap || ncap > (size_t)-1 / sizeof(a->v[0]))
			pish_die("out of memory");
		a->v = pish_xrealloc(a->v, ncap * sizeof(a->v[0]));
		a->cap = ncap;
	}
	if (dup)
		a->v[a->n] = pish_xstrdup(s);
	else
		a->v[a->n] = s;
	a->n++;
}

static void
namev_sort(a)
struct namev *a;
{
	size_t i;
	size_t j;
	char *t;

	for (i = 1; i < a->n; i++) {
		for (j = i; j > 0 && strcmp(a->v[j - 1], a->v[j]) > 0; j--) {
			t = a->v[j - 1];
			a->v[j - 1] = a->v[j];
			a->v[j] = t;
		}
	}
}

static void
namev_free(a, free_names)
struct namev *a;
int free_names;
{
	size_t i;

	if (free_names) {
		for (i = 0; i < a->n; i++)
			free(a->v[i]);
	}
	free(a->v);
	a->v = 0;
	a->n = 0;
	a->cap = 0;
}

static int
write_str(s)
char *s;
{
	return pish_full_write(1, s, strlen(s));
}

static int
write_line(s)
char *s;
{
	if (write_str(s) < 0)
		return -1;
	if (pish_full_write(1, "\n", 1) < 0)
		return -1;
	return 0;
}

static int
print_names(a)
struct namev *a;
{
	size_t i;

	for (i = 0; i < a->n; i++) {
		if (write_line(a->v[i]) < 0)
			return LS_WRITE;
	}
	return LS_OK;
}

static int
list_dir(path, all)
char *path;
int all;
{
	struct pish_dir *d;
	struct namev names;
	char *name;
	int err;
	int status;

	names.v = 0;
	names.n = 0;
	names.cap = 0;
	d = pish_dir_open(path);
	if (d == 0) {
		pish_warn_errno1("open", path);
		return LS_FAIL;
	}

	while ((name = pish_dir_next(d)) != 0) {
		if (!all && name[0] == '.')
			continue;
		namev_add(&names, name, 1);
	}
	err = pish_dir_error(d);
	namev_sort(&names);
	status = print_names(&names);
	namev_free(&names, 1);

	if (pish_dir_close(d) < 0 && status != LS_WRITE) {
		pish_warn_errno1("close", path);
		status = LS_FAIL;
	}
	if (status == LS_WRITE) {
		pish_warn_errno("write");
		return LS_WRITE;
	}
	if (err != 0) {
		errno = err;
		pish_warn_errno1("read", path);
		return LS_FAIL;
	}
	return status;
}

static int
print_header(path)
char *path;
{
	if (write_str(path) < 0)
		return -1;
	if (write_line(":") < 0)
		return -1;
	return 0;
}

static int
is_dir(path, isdir)
char *path;
int *isdir;
{
	struct stat st;

	if (stat(path, &st) < 0)
		return -1;
	*isdir = S_ISDIR(st.st_mode);
	return 0;
}

int
main(argc, argv)
int argc;
char **argv;
{
	struct namev files;
	struct namev dirs;
	int all;
	int c;
	int dir;
	int headers;
	int printed;
	int r;
	int status;
	size_t i;
	size_t operands;

	pish_init(argv[0]);
	all = 0;
	while ((c = pish_getopt(argc, argv, "a")) != -1) {
		if (c == 'a')
			all = 1;
		else {
			pish_warn("unknown option");
			return 2;
		}
	}

	if (pish_optind == argc) {
		r = list_dir(".", all);
		if (r == LS_OK)
			return 0;
		return 1;
	}

	files.v = 0;
	files.n = 0;
	files.cap = 0;
	dirs.v = 0;
	dirs.n = 0;
	dirs.cap = 0;
	status = 0;
	operands = (size_t)(argc - pish_optind);

	while (pish_optind < argc) {
		if (is_dir(argv[pish_optind], &dir) < 0) {
			pish_warn_errno1("stat", argv[pish_optind]);
			status = 1;
		} else if (dir) {
			namev_add(&dirs, argv[pish_optind], 0);
		} else {
			namev_add(&files, argv[pish_optind], 0);
		}
		pish_optind++;
	}

	namev_sort(&files);
	namev_sort(&dirs);
	headers = operands > 1 && dirs.n > 0;
	printed = 0;

	r = print_names(&files);
	if (r == LS_WRITE) {
		pish_warn_errno("write");
		namev_free(&files, 0);
		namev_free(&dirs, 0);
		return 1;
	}
	if (files.n > 0)
		printed = 1;

	for (i = 0; i < dirs.n; i++) {
		if (headers) {
			if (printed && write_line("") < 0) {
				pish_warn_errno("write");
				namev_free(&files, 0);
				namev_free(&dirs, 0);
				return 1;
			}
			if (print_header(dirs.v[i]) < 0) {
				pish_warn_errno("write");
				namev_free(&files, 0);
				namev_free(&dirs, 0);
				return 1;
			}
		}
		r = list_dir(dirs.v[i], all);
		if (r == LS_WRITE) {
			namev_free(&files, 0);
			namev_free(&dirs, 0);
			return 1;
		}
		if (r != LS_OK)
			status = 1;
		printed = 1;
	}

	namev_free(&files, 0);
	namev_free(&dirs, 0);
	return status;
}
