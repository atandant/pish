/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <errno.h>
#include <unistd.h>

/*
 * Loop write(2) until the full buffer is delivered.
 *
 * EINTR is retried: a signal that interrupts a partial write is not a
 * real I/O failure and the caller's diagnostics policy would otherwise
 * report a misleading "Interrupted system call".
 *
 * A return value of zero from write(2) is not expected for n > 0 and is
 * treated as an error.  errno is forced to EIO so callers that report
 * with pish_warn_errno do not print stale or "Success" text.
 */

int
pish_full_write(fd, buf, n)
int fd;
char *buf;
unsigned n;
{
	int r;

	while (n > 0) {
		r = write(fd, buf, n);
		if (r < 0) {
			if (errno == EINTR)
				continue;
			return -1;
		}
		if (r == 0) {
			errno = EIO;
			return -1;
		}
		buf += r;
		n -= r;
	}
	return 0;
}
