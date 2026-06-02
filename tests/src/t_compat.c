/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * ABI smoke tests for the platform C library or configured pish compat
 * layer.  In the default build this checks the host libc contracts pish
 * relies on.  With CONFIG=config.ack-linux386.mk the same binary exercises
 * include/compat/ack-linux386 and lib/compat/ack-linux386 directly.
 */

#include <dirent.h>
#include <errno.h>
#include <grp.h>
#include <pwd.h>
#include <stdio.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <unistd.h>

#ifndef S_ISDIR
#define S_ISDIR(m) (((m) & S_IFMT) == S_IFDIR)
#endif

static int
pass(desc)
char *desc;
{
	printf("ok - %s\n", desc);
	return 0;
}

static int
fail(desc)
char *desc;
{
	printf("not ok - %s\n", desc);
	return 1;
}

static int
test_stat_contract()
{
	struct stat st;
	int bad;

	bad = 0;
	errno = 0;
	if (stat("./no-such-pish-compat-probe", &st) < 0 && errno == ENOENT)
		pass("compat stat failure sets ENOENT");
	else
		bad |= fail("compat stat failure sets ENOENT");

	errno = 0;
	if (stat(".", &st) == 0 && S_ISDIR(st.st_mode))
		pass("compat stat dot reports directory");
	else
		bad |= fail("compat stat dot reports directory");

	return bad;
}

static int
test_getcwd_contract()
{
	char buf[512];
	char tiny[1];
	int bad;

	bad = 0;
	errno = 0;
	if (getcwd(buf, sizeof(buf)) != 0 && buf[0] == '/')
		pass("compat getcwd returns absolute path");
	else
		bad |= fail("compat getcwd returns absolute path");

	errno = 0;
	if (getcwd(tiny, sizeof(tiny)) == 0 && errno == ERANGE)
		pass("compat getcwd small buffer sets ERANGE");
	else
		bad |= fail("compat getcwd small buffer sets ERANGE");

	return bad;
}

static int
test_dir_contract()
{
	DIR *d;
	struct dirent *e;
	int saw_dot;
	int saw_dotdot;
	int bad;

	bad = 0;
	saw_dot = 0;
	saw_dotdot = 0;
	d = opendir(".");
	if (d == 0)
		return fail("compat opendir opens dot");
	pass("compat opendir opens dot");

	errno = 0;
	while ((e = readdir(d)) != 0) {
		if (strcmp(e->d_name, ".") == 0)
			saw_dot = 1;
		if (strcmp(e->d_name, "..") == 0)
			saw_dotdot = 1;
	}
	if (errno == 0)
		pass("compat readdir reaches clean eof");
	else
		bad |= fail("compat readdir reaches clean eof");
	if (saw_dot && saw_dotdot)
		pass("compat readdir sees dot entries");
	else
		bad |= fail("compat readdir sees dot entries");
	if (closedir(d) == 0)
		pass("compat closedir succeeds");
	else
		bad |= fail("compat closedir succeeds");

	errno = 0;
	d = opendir("./no-such-pish-compat-probe");
	if (d == 0 && errno == ENOENT)
		pass("compat opendir failure sets ENOENT");
	else {
		bad |= fail("compat opendir failure sets ENOENT");
		if (d != 0)
			closedir(d);
	}

	return bad;
}

static int
test_id_contract()
{
	int bad;

	bad = 0;
	if (getpwuid((uid_t)4294967290UL) == 0)
		pass("compat getpwuid may report no entry");
	else
		pass("compat getpwuid may report an entry");
	if (getgrgid((gid_t)4294967290UL) == 0)
		pass("compat getgrgid may report no entry");
	else
		pass("compat getgrgid may report an entry");
	return bad;
}

int
main()
{
	int bad;

	bad = 0;
	bad |= test_stat_contract();
	bad |= test_getcwd_contract();
	bad |= test_dir_contract();
	bad |= test_id_contract();
	return bad;
}
