pish agent operating guide
==========================

This file is mandatory guidance for AI agents and human-assisted agents
working in this repository.  It is intentionally explicit.  pish is a small C
userland project, and most mistakes come from silent drift: unclear versions,
unreviewable commits, undocumented behavior changes, casual option creep, or
modern C features that break ACK.

When this file conflicts with a user instruction, follow the user instruction
for that turn.  When this file conflicts with SPEC about command behavior,
SPEC wins unless the task is to deliberately update SPEC.


Repository truth sources
------------------------

Use these files as the project contract:

    SPEC        binding behavior and project policy
    README      user-facing overview and supported command list
    Makefile    build, install, and test wiring
    tests/      POSIX sh command tests and small C library test helpers

SPEC is binding.  If implementation behavior changes, update SPEC in the same
logical change.  Do not let code, tests, README, and SPEC disagree.

SPEC is also a compatibility archive.  Some old sections are deliberately kept
because they contain project history, ACK assumptions, portability notes, and
design rationale that may be risky or wrong if casually rewritten.  Do not
clean up, modernize, or normalize the whole SPEC while making command changes.

Freeze these SPEC areas unless the task is specifically to audit or replace
that policy:

    version numbers, release targets, and historical stage names
    broad project identity and non-goal prose
    old toolchain/bootstrap notes
    repository layout history
    implementation phase planning
    compatibility commentary whose current correctness is uncertain
    large wording cleanups not needed for the behavior being changed

Still update or create SPEC entries when behavior changes:

    supported command forms and options
    operand semantics
    stdout and stderr behavior
    exit statuses
    runtime and usage errors
    intentionally unsupported behavior
    command-specific implementation constraints
    test policy when the required coverage changes

When a frozen area conflicts with the current implementation during unrelated
work, note the mismatch in the final response or a bucket file instead of
rewriting it opportunistically.  Update frozen SPEC text only in a deliberate,
reviewable policy patch.

README must match the actual supported command set.  If a command is added to
the build, update README if it lists supported commands.

Bucket files such as bucket*.txt are planning notes, not binding behavior.
They are useful for task tracking, but they do not override SPEC.


Version policy
--------------

pish uses SemVer-style release tags:

    vMAJOR.MINOR.PATCH

Do not invent four-component versions such as:

    v0.0.1.1
    0.1.0.1

Current policy:

    current release: none
    next release target: v0.1.0
    current checkout wording: unreleased, targeting v0.1.0

Use release candidates only when preparing a real tag:

    v0.1.0-rc.1
    v0.1.0-rc.2

Meaning of version components before 1.0:

    PATCH increments are for fixes only.
    MINOR increments are for new supported commands, options, or documented
        behavior changes.
    MAJOR stays 0 until the project is ready to promise stable documented
        behavior for script users.

Examples:

    v0.1.1  fix ls output failure handling, fix ACK build issue, fix tests
    v0.2.0  add chmod, add cp, add ls -l, or change documented behavior
    v1.0.0  first stable compatibility promise

Wording rules:

    Use "unreleased, targeting v0.1.0" for the current working tree.
    Use "the first release" when the exact number is not important.
    Use "pre-1.0" for broad compatibility policy.
    Do not call an incomplete development checkout "released".

When changing version text, update all affected user-facing and binding files
in the same logical change.  At minimum, check SPEC and README.  If release
notes or manpages are later added, update those too.


Version patch format
--------------------

A version-policy patch must be deliberate and reviewable.  It should not be
mixed with unrelated command implementation work unless the implementation
requires the version-policy change.

A proper version-policy patch should contain:

    1. The new version target or release tag.
    2. The status wording, for example "unreleased, targeting v0.1.0".
    3. The reason for the change.
    4. Any changed release rules, if applicable.
    5. Synchronized updates to SPEC, README, and other affected docs.

Do not update only one occurrence of a version string and leave nearby policy
text stale.  Search for old version strings before finishing:

    0.0.1
    0.0.2
    v0.0.1
    v0.1.0
    release
    unreleased

Do not blindly replace every match.  Some historical text may need a wording
change instead of a mechanical version substitution.


Git workflow
------------

Keep changes small, reviewable, and behaviorally coherent.

Before editing:

    git status --short

Notice existing user or agent changes.  Do not revert, rewrite, or stage
unrelated changes unless the user explicitly asks.

During work:

    Keep code, tests, SPEC, README, and Makefile in sync.
    Prefer one focused behavioral change per commit.
    Do not mix formatting churn with logic changes.
    Do not commit generated build outputs from bin/ or obj/.
    Remove temporary scratch files before finishing.

Before committing:

    git diff --check
    make test
    git status --short

ACK remains the canonical compiler.  If ACK is available and the change touches
portability-sensitive C code, also run the ACK profile:

    make clean
    make CONFIG=config.ack-linux386.mk test

If ACK is unavailable, say so clearly.  Do not claim ACK verification passed.

Commit style:

    Use a short imperative subject.
    Mention the command or subsystem first when useful.
    Explain behavior and compatibility impact in the body when non-obvious.

Good subjects:

    ls: add sorted one-column baseline
    spec: standardize pre-1.0 version policy
    touch: avoid blocking on FIFO create path

Avoid vague subjects:

    update files
    fix stuff
    changes

Do not create a commit if tests are known failing unless the user explicitly
asks for a checkpoint commit.  If committing with known failures, the commit
message must state what fails and why.


Build and test rules
--------------------

The normal verification command is:

    make test

Tests must remain POSIX sh based.  Do not add pytest, bats, Python, Perl, or
other framework dependencies for the core test suite.

Use targeted checks while iterating, but run the appropriate broader check
before declaring work complete.  For command behavior changes, add or update
the command's tests.  Small command suites may stay in flat
tests/<number>-<command>.sh files during the migration.  Large or growing
command suites should live under tests/cmd/<command>/ as POSIX sh files split
by behavior cluster, for example tests/cmd/ls/001-basic.sh.

Do not keep growing giant command test files.  Split a command's tests when
the file is roughly 150 to 200 lines, when setup for one behavior pollutes
unrelated cases, or when a reviewer cannot summarize the file in one phrase.
Use numeric prefixes in nested command test filenames only for readable stable
execution order.

Tests should be deterministic:

    Do not depend on host /bin/ls output.
    Do not depend on locale collation.
    Do not depend on filesystem creation order.
    Set TZ where exact time formatting is asserted.
    Use cmp or diff against expected files for exact output.

Tests should check:

    stdout
    stderr where practical
    exit status
    file creation/removal effects
    partial failure behavior
    -- handling where supported
    stdout write failures where practical through the existing /dev/full helper


C dialect and portability
-------------------------

pish code must be ACK-compatible C.  Use conservative old-style C in source
files.

Do not require:

    C99
    C11
    compiler extensions
    gcc-only behavior
    clang-only behavior

Forbidden unless SPEC is deliberately changed:

    // comments
    mixed declarations and statements
    variable length arrays
    designated initializers
    compound literals
    inline functions
    long long
    variadic macros
    __attribute__
    typeof
    statement expressions
    pragma tricks
    compiler builtins

Preferred function style:

    static int
    helper(arg)
    char *arg;
    {
            return 0;
    }

Declarations belong at the start of a block.  Keep control flow direct.
Avoid callbacks unless they remove real complexity and are ACK-safe.

Use project helpers where they exist:

    pish_init
    pish_warn variants
    pish_getopt
    pish_full_write
    pish_read_retry
    pish_copy_fd
    pish_xmalloc
    pish_xrealloc
    pish_xstrdup
    pish_dir_open / pish_dir_next / pish_dir_error / pish_dir_close

Do not reach into lib/*.c internals from src/*.c.  Commands may call only
interfaces declared in include/pish.h plus normal libc/system interfaces.


Command implementation style
----------------------------

Use one source file per command:

    src/ls.c
    src/rm.c
    src/touch.c

Do not create command bundles or include one command's .c file from another.

Keep helpers file-local unless a helper has a real second caller and belongs
in lib/.  Do not add public helpers because they might be useful someday.

Command behavior rules:

    Parse normal short options with pish_getopt unless SPEC says otherwise.
    Unknown options are usage errors and exit 2.
    Runtime failures exit 1.
    Success exits 0.
    Continue after per-operand failures when safe and documented.
    Do not report success after a known output failure.
    Do not add unsupported GNU options casually.

Use pish_full_write for stdout.  stdio is allowed only when it does not hide
required read, write, close, or flush errors.

For filesystem commands, let syscalls decide permission and existence results.
Do not precheck permissions with access(2) unless SPEC explicitly requires it.


Commenting style
----------------

Comments should preserve project decisions, portability constraints, and
non-obvious error handling.  They should not narrate obvious syntax.

Good comments explain:

    why a syscall is used instead of a convenience wrapper
    why stat or lstat was chosen
    why a command intentionally omits a GNU/POSIX feature
    why an error path continues or stops
    why code avoids a tempting modern C/library feature
    ACK portability constraints

Bad comments merely restate code:

    /* increment i */
    /* open the file */
    /* return success */

Every new source file should start with:

    /* SPDX-License-Identifier: GPL-2.0-only */

Prefer short file-level comments only when they capture policy.  Do not add a
large banner comment to every trivial command.


Diagnostics and output
----------------------

Diagnostics go to stderr and begin with the program name through the pish_warn
family.  Keep diagnostics concise.

General forms:

    program: message
    program: operand: message
    program: operand: message: strerror(errno)

No colored diagnostics.  No localization.  No verbose usage banners unless
SPEC later requires them.

Output is byte-oriented.  Do not add Unicode, quoting, escaping, or
locale-sensitive behavior unless SPEC is deliberately updated.


ls-specific guardrails
----------------------

The first ls baseline is intentionally small:

    ls
    ls -a
    ls path...
    ls -a path...
    ls -- path...

Keep it one entry per line.  Do not add columns, colors, -l, -R, -d, -A, -F,
or locale collation as incidental cleanup.

Directory iteration must use the pish_dir_* API.  Do not grow a separate
directory abstraction inside src/ls.c.

Do not use:

    scandir
    alphasort
    dirent.d_type
    dirent.d_ino
    dirent.d_reclen
    dirent.d_off

Sort bytewise with strcmp unless SPEC is deliberately changed.


Security and destructive commands
---------------------------------

Be conservative with destructive commands.

For rm:

    Do not add recursive behavior casually.
    Never remove "." or "..".
    Keep refusal behavior documented and tested.

For mkdir, rmdir, touch, rm, and future cp/mv/chmod-like commands:

    Treat partial failures honestly.
    Preserve errno before diagnostics when another call may overwrite it.
    Avoid time-of-check/time-of-use permission prechecks.
    Do not hide failures to make tests pass.


Final response expectations
---------------------------

When finishing a task, summarize:

    what changed
    why it matches SPEC or what SPEC was changed to say
    what verification ran
    what was not verified
    any unrelated existing worktree changes noticed but not touched

Do not claim tests passed if they were not run.  Do not claim ACK passed if it
was unavailable or not executed.
