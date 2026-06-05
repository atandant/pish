/* SPDX-License-Identifier: GPL-2.0-only */

/*
 * pish.h -- public interface to the internal support library.
 *
 * Commands include this header and link lib/*.o; they must not reach into
 * individual lib/*.c files.  Everything here is intentionally small and
 * POSIX-oriented: diagnostics, option parsing, byte I/O, directory iteration,
 * and helpers shared by ls/mkdir/wc-style utilities.
 *
 * Initialization: every command calls pish_init(argv[0]) once before other
 * helpers.  That sets pish_progname, resets SIGPIPE to default (see prog.c),
 * and installs the stderr-failure atexit hook used by error.c.
 */

#ifndef PISH_H
#define PISH_H

#include <stddef.h>
#include <sys/types.h>		/* size_t, off_t, time_t, nlink_t */

extern char *pish_progname;

void pish_init(char *argv0);

void pish_warn(char *s);
void pish_warn1(char *s, char *a);
void pish_warn_errno(char *s);
void pish_warn_errno1(char *s, char *a);

/*
 * Write a string to stderr with EINTR retry.  Returns 0 on success, -1 on
 * failure (also calls pish_stderr_failed()).  Used for non-diagnostic stderr
 * output such as rm -i prompts.
 */
int pish_err_write(char *s);

/*
 * Write s to stderr with each single quote escaped as '\'' for embedding
 * inside single-quoted text.  Returns 0 or -1 like pish_err_write.
 */
int pish_err_write_sqquoted(char *s);

/*
 * Internal: error.c calls this when a stderr write fails so that
 * an atexit hook installed by pish_init() can override an otherwise
 * successful exit status with 1.  Not intended for command use.
 */
void pish_stderr_failed(void);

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
int pish_read_retry(int fd, char *buf, unsigned n);
int pish_copy_fd(int in, int out);

/*
 * Read one line from fd into buf (NUL-terminated).  Sets *overlong when more
 * than cap-1 bytes precede the newline; additional bytes are read until the
 * newline or EOF.  Returns 0 on success, -1 on read error.
 */
int pish_read_line(int fd, char *buf, unsigned cap, int *overlong);

int pish_is_dot_or_dotdot(char *s);
int pish_parse_octal_mode(char *s, unsigned *out);

/*
 * Resolve a chmod-style mode operand.  s is octal (absolute; base ignored)
 * or a symbolic list applied to base's permission bits.  umask_val is the
 * process umask, applied only to symbolic clauses that omit the who list.
 * Accepts who [ugoa], ops + - =, and perms [rwx]; the X perm, the s/t
 * special-bit letters, and the u/g/o class-copy form are not yet supported.
 * Returns 0 on success, -1 if the operand is malformed.
 */
int pish_apply_mode(char *s, unsigned base, unsigned umask_val, unsigned *out);

/*
 * Directory iteration.  Opaque to callers; allocated by pish_dir_open
 * and freed by pish_dir_close.  pish_dir_next returns the next entry
 * name (including "." and "..") or 0 at end of directory or on error.
 * After a 0 return, pish_dir_error returns 0 for clean EOF or an errno
 * value for a readdir failure.
 */
struct pish_dir;
struct pish_dir *pish_dir_open(char *path);
char *pish_dir_next(struct pish_dir *d);
int pish_dir_error(struct pish_dir *d);
int pish_dir_close(struct pish_dir *d);

/*
 * Format a file mode as the conventional 10-char ls -l string into
 * out, e.g. "-rwxr-xr-x".  out must point to at least 11 bytes; the
 * function writes a trailing NUL.  Handles setuid/setgid/sticky.
 */
void pish_fmt_mode(unsigned mode, char *out);

/*
 * Return the single-letter type code for ls -l's first column:
 * '-' regular, 'd' dir, 'l' symlink, 'c' chrdev, 'b' blkdev,
 * 'p' fifo, 's' socket, '?' unknown.
 */
int pish_type_letter(unsigned mode);

/*
 * Format mtime as a 12-character ls -l time field into out.  out must
 * point to at least 13 bytes; the function writes a trailing NUL.
 * If mtime is within ~6 months of now (past or future), the form is
 * "Mmm dd HH:MM"; otherwise "Mmm dd  YYYY".  Uses localtime; tests
 * must pin TZ if they assert exact output.
 */
void pish_fmt_ls_time(long mtime, long now, char *out);

/*
 * uid/gid to name with internal cache (true LRU, negative caching).
 * Returned pointer is valid until the next call to the same family
 * of functions.  On lookup miss the cache stores and returns the
 * decimal string form of the id.
 */
char *pish_uid_name(unsigned uid);
char *pish_gid_name(unsigned gid);

#endif
