#!/bin/bash

PISH_TEST_NAME=rmdir
. "$PISH_TEST_LIB"

mkdir "$tmp/a" "$tmp/b" "$tmp/nonempty" "$tmp/keep"
printf "x\n" >"$tmp/nonempty/file"

"$PISH_ROOT/bin/rmdir" "$tmp/a" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/a" && test ! -e "$tmp/b"; then ok "rmdir removes multiple directories"; else not_ok "rmdir removes multiple directories"; fi

check_status_stderr "rmdir missing operand" 2 "$PISH_ROOT/bin/rmdir"
check_status_stderr "rmdir rejects unknown option" 2 "$PISH_ROOT/bin/rmdir" -p "$tmp/keep"

mkdir "$tmp/-x"
"$PISH_ROOT/bin/rmdir" -- "$tmp/-x" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/-x"; then ok "rmdir -- allows option-looking directory"; else not_ok "rmdir -- allows option-looking directory"; fi

"$PISH_ROOT/bin/rmdir" "$tmp/nonempty" "$tmp/keep" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/nonempty" && test ! -e "$tmp/keep" && test -s "$tmp/err"; then
	ok "rmdir continues after non-empty directory"
else
	not_ok "rmdir continues after non-empty directory"
fi

finish
