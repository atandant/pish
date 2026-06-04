/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * Program bootstrap: argv0 -> pish_progname, SIGPIPE default, atexit hook.
 */

#include "pish.h"

#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

char *pish_progname = "pish";

/*
 * Set to 1 by pish_stderr_failed() when error.c observes a write(2)
 * failure on file descriptor 2.  The atexit hook below converts a
 * would-be successful exit into status 1 so that diagnostics lost to
 * a broken stderr are still reflected in the program's exit code.
 */
static int pish_stderr_bad = 0;

void
pish_stderr_failed()
{
	pish_stderr_bad = 1;
}

static void
pish_at_exit()
{
	if (pish_stderr_bad) {
		/*
		 * Flush stdout before _exit; _exit skips stdio cleanup,
		 * and a future command that buffers its output would
		 * otherwise lose data.  Current commands write through
		 * pish_full_write() and do not buffer, but flushing is
		 * still correct and cheap.
		 */
		(void)fflush(stdout);
		_exit(1);
	}
}

void
pish_init(argv0)
char *argv0;
{
	char *p;

	if (argv0 == 0 || argv0[0] == '\0') {
		pish_progname = "pish";
	} else {
		p = argv0;
		while (*argv0 != '\0') {
			if (*argv0 == '/')
				p = argv0 + 1;
			argv0++;
		}
		if (*p == '\0')
			pish_progname = "pish";
		else
			pish_progname = p;
	}

	/*
	 * A parent process may have set SIGPIPE to SIG_IGN before
	 * exec; that disposition is inherited across exec and would
	 * cause commands like "yes" to loop forever in pipelines such
	 * as "yes | head -1".  Reset to the default so a broken pipe
	 * terminates the process the conventional Unix way.
	 */
	(void)signal(SIGPIPE, SIG_DFL);

	(void)atexit(pish_at_exit);
}
