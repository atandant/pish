/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <unistd.h>

int
pish_full_write(fd, buf, n)
int fd;
char *buf;
unsigned n;
{
	int r;

	while (n > 0) {
		r = write(fd, buf, n);
		if (r <= 0)
			return -1;
		buf += r;
		n -= r;
	}
	return 0;
}
