#!/bin/sh

PISH_TEST_NAME=pwd-basic
. "$PISH_TEST_LIB"

"$PISH_ROOT/bin/pwd" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -s "$tmp/out" && test ! -s "$tmp/err"; then ok "pwd default output"; else not_ok "pwd default output"; fi

"$PISH_ROOT/bin/pwd" -P >"$tmp/out" 2>"$tmp/err"
got=$?
IFS= read -r line <"$tmp/out"
case "$line" in
/*) abs=1 ;;
*) abs=0 ;;
esac
if test "$got" -eq 0 && test "$abs" -eq 1; then ok "pwd -P prints absolute path"; else not_ok "pwd -P prints absolute path"; fi

PWD=/no/such/path "$PISH_ROOT/bin/pwd" -L >"$tmp/out" 2>"$tmp/err"
got=$?
IFS= read -r line <"$tmp/out"
case "$line" in
/*) abs=1 ;;
*) abs=0 ;;
esac
if test "$got" -eq 0 && test "$abs" -eq 1; then ok "pwd -L falls back when PWD is invalid"; else not_ok "pwd -L falls back when PWD is invalid"; fi

"$PISH_ROOT/bin/pwd" -- >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -s "$tmp/out" && test ! -s "$tmp/err"; then ok "pwd -- succeeds"; else not_ok "pwd -- succeeds"; fi

finish
