#!/bin/sh

PISH_TEST_NAME=rm-errors
. "$PISH_TEST_LIB"

check_status_stderr "rm missing operand" 2 "$PISH_ROOT/bin/rm"
check_status_stderr "rm rejects recursive option" 2 "$PISH_ROOT/bin/rm" -r "$tmp/x"
check_status_stderr "rm rejects uppercase recursive option" 2 "$PISH_ROOT/bin/rm" -R "$tmp/x"
check_status_stderr "rm rejects interactive option" 2 "$PISH_ROOT/bin/rm" -i "$tmp/x"

make_file "$tmp/keep" "keep
"
"$PISH_ROOT/bin/rm" "$tmp/missing" "$tmp/keep" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test ! -e "$tmp/keep" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "rm continues after missing file"
else
	not_ok "rm continues after missing file"
fi

finish
