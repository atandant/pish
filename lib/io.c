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

/*
 * Single read(2) with EINTR retry only.  Short reads are returned to
 * the caller as-is; this is the right primitive for byte pumps where
 * the caller drives the loop and wants to react to each chunk.
 *
 * Returns the number of bytes read (which may be less than n, including
 * 0 for end of file), or -1 on a genuine error with errno preserved.
 */
int
pish_read_retry(fd, buf, n)
int fd;
char *buf;
unsigned n;
{
	int r;

	for (;;) {
		r = read(fd, buf, n);
		if (r >= 0)
			return r;
		if (errno != EINTR)
			return -1;
	}
}

/*
 * Copy bytes from in to out until end of input.  Uses an internal
 * 8 KiB buffer; if a caller needs different sizing it should write its
 * own loop with pish_read_retry and pish_full_write.
 *
 * Return values let the caller distinguish input from output failure
 * so diagnostics name the right file:
 *      0  end of input reached cleanly
 *     -1  read failed (errno preserved)
 *     -2  write failed (errno preserved)
 *
 * 8 KiB is a deliberate compromise: small enough for 16-bit ACK
 * targets, large enough that the per-call syscall overhead is amortized.
 */
int
pish_copy_fd(in, out)
int in;
int out;
{
	char buf[8192];
	int n;

	for (;;) {
		n = pish_read_retry(in, buf, sizeof(buf));
		if (n < 0)
			return -1;
		if (n == 0)
			return 0;
		if (pish_full_write(out, buf, n) < 0)
			return -2;
	}
}

int
pish_read_line(fd, buf, cap, overlong)
int fd;
char *buf;
unsigned cap;
int *overlong;
{
	unsigned n;
	int r;
	char c;

	if (cap == 0 || overlong == 0)
		return -1;
	*overlong = 0;
	n = 0;
	for (;;) {
		r = pish_read_retry(fd, &c, 1);
		if (r < 0)
			return -1;
		if (r == 0) {
			buf[n] = '\0';
			return 0;
		}
		if (c == '\n') {
			buf[n] = '\0';
			return 0;
		}
		if (n + 1 < cap) {
			buf[n] = c;
			n++;
		} else
			*overlong = 1;
	}
}
