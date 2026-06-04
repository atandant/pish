/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * yes -- write "y" or the argument list forever on stdout.
 *
 * Relies on pish_init() resetting SIGPIPE to default so a downstream
 * command that stops reading (head, head -1) terminates yes via SIGPIPE
 * instead of spinning with EPIPE ignored from a parent shell.
 */

#include "pish.h"

#include <string.h>

int
main(argc, argv)
int argc;
char **argv;
{
	int i;

	pish_init(argv[0]);
	for (;;) {
		if (argc == 1) {
			if (pish_full_write(1, "y\n", 2) < 0)
				return 1;
		} else {
			for (i = 1; i < argc; i++) {
				if (pish_full_write(1, argv[i], strlen(argv[i])) < 0)
					return 1;
				if (i + 1 < argc) {
					if (pish_full_write(1, " ", 1) < 0)
						return 1;
				}
			}
			if (pish_full_write(1, "\n", 1) < 0)
				return 1;
		}
	}
}
