pish agent workflow
===================

Git workflow
------------

Use small, reviewable commits that keep behavior, tests, and documentation
in sync.

Before committing:

    make test

For release commits:

    make test
    git tag -a vX.Y.Z -m "pish X.Y.Z"

Do not commit generated build outputs from bin/ or obj/.

Project rules
-------------

SPEC is binding.  If implementation behavior changes, update SPEC
deliberately in the same change.

ACK remains the canonical compiler.  Host compilers may be used only as a
local diagnostic fallback when ACK is unavailable.

Tests must stay POSIX sh based and avoid Python, Perl, pytest, bats, and
other framework dependencies.

Keep command implementations small, separate, and ACK-compatible.  Avoid
modern C features forbidden by SPEC.
