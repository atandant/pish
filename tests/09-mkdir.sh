#!/bin/sh

PISH_TEST_NAME=mkdir
. "$PISH_TEST_LIB"

"$PISH_ROOT/bin/mkdir" "$tmp/a" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -d "$tmp/a" && test -d "$tmp/b"; then ok "mkdir creates multiple directories"; else not_ok "mkdir creates multiple directories"; fi

"$PISH_ROOT/bin/mkdir" -m 700 "$tmp/mode" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -d "$tmp/mode"; then ok "mkdir accepts octal mode"; else not_ok "mkdir accepts octal mode"; fi

"$PISH_ROOT/bin/mkdir" -- "$tmp/-m" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -d "$tmp/-m"; then ok "mkdir -- allows option-looking directory"; else not_ok "mkdir -- allows option-looking directory"; fi

check_status_stderr "mkdir missing operand" 2 "$PISH_ROOT/bin/mkdir"
check_status_stderr "mkdir rejects unknown option" 2 "$PISH_ROOT/bin/mkdir" -p "$tmp/p"
check_status_stderr "mkdir rejects invalid mode digit" 2 "$PISH_ROOT/bin/mkdir" -m 778 "$tmp/bad"
check_status_stderr "mkdir rejects empty mode" 2 "$PISH_ROOT/bin/mkdir" -m "" "$tmp/bad"
check_status_stderr "mkdir rejects missing mode argument" 2 "$PISH_ROOT/bin/mkdir" -m

"$PISH_ROOT/bin/mkdir" "$tmp/a" "$tmp/c" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/c" && test -s "$tmp/err"; then ok "mkdir continues after existing directory"; else not_ok "mkdir continues after existing directory"; fi

finish
