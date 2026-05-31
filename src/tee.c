/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <fcntl.h>
#include <unistd.h>

/*
 * tee opens each output path with O_WRONLY|O_CREAT.  It does not use
 * O_NOFOLLOW: a symlink at a named output path will be followed and the
 * link target truncated (or appended to).  Treat tee output paths as
 * trusted; do not point tee at attacker-writable directories.
 */

int
main(argc, argv)
int argc;
char **argv;
{
	int c;
	int append;
	int *fds;
	int nfiles;
	int i;
	int flags;
	int status;
	char buf[8192];
	int n;

	pish_init(argv[0]);
	append = 0;
	while ((c = pish_getopt(argc, argv, "a")) != -1) {
		if (c == 'a')
			append = 1;
		else {
			pish_warn("unknown option");
			return 2;
		}
	}

	nfiles = argc - pish_optind;
	fds = pish_xmalloc(sizeof(int) * (nfiles == 0 ? 1 : nfiles));
	status = 0;
	flags = O_WRONLY | O_CREAT;
	if (append)
		flags |= O_APPEND;
	else
		flags |= O_TRUNC;

	for (i = 0; i < nfiles; i++) {
		fds[i] = open(argv[pish_optind + i], flags, 0666);
		if (fds[i] < 0) {
			pish_warn_errno1("open", argv[pish_optind + i]);
			status = 1;
		}
	}

	for (;;) {
		n = read(0, buf, sizeof(buf));
		if (n < 0) {
			if (errno == EINTR)
				continue;
			pish_warn_errno("read");
			status = 1;
			break;
		}
		if (n == 0)
			break;
		if (pish_full_write(1, buf, n) < 0) {
			pish_warn_errno("write");
			status = 1;
			break;
		}
		for (i = 0; i < nfiles; i++) {
			if (fds[i] >= 0 && pish_full_write(fds[i], buf, n) < 0) {
				pish_warn_errno1("write", argv[pish_optind + i]);
				close(fds[i]);
				fds[i] = -1;
				status = 1;
			}
		}
	}

	for (i = 0; i < nfiles; i++) {
		if (fds[i] >= 0 && close(fds[i]) < 0) {
			pish_warn_errno1("close", argv[pish_optind + i]);
			status = 1;
		}
	}
	return status;
}
