#!/bin/sh

PISH_TEST_NAME=ls-basic
. "$PISH_TEST_LIB"

mkdir "$tmp/base"
printf "z\n" >"$tmp/base/zeta"
printf "a\n" >"$tmp/base/alpha"
printf "dot\n" >"$tmp/base/.hidden"

(
	cd "$tmp/base" || exit 1
	"$PISH_ROOT/bin/ls" >"$tmp/out" 2>"$tmp/err"
)
got=$?
printf "alpha\nzeta\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls lists visible current-directory entries sorted"; else not_ok "ls lists visible current-directory entries sorted"; fi

"$PISH_ROOT/bin/ls" "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls directory lists that directory"; else not_ok "ls directory lists that directory"; fi

"$PISH_ROOT/bin/ls" -1 "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -1 keeps one-entry-per-line output"; else not_ok "ls -1 keeps one-entry-per-line output"; fi

"$PISH_ROOT/bin/ls" "$tmp/base/zeta" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/base/zeta" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls file prints operand"; else not_ok "ls file prints operand"; fi

finish
