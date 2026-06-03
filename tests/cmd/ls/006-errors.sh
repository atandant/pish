#!/bin/sh

PISH_TEST_NAME=ls-errors
. "$PISH_TEST_LIB"

check_status_stderr "ls rejects unknown option" 2 "$PISH_ROOT/bin/ls" -R

printf "ok\n" >"$tmp/good"
"$PISH_ROOT/bin/ls" "$tmp/missing" "$tmp/good" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/good" >"$tmp/want"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then ok "ls missing operand reports and continues"; else not_ok "ls missing operand reports and continues"; fi

check_dev_full "ls reports stdout failure" 1 "$PISH_ROOT/bin/ls" "$tmp/good"

finish
