#!/bin/sh

PISH_TEST_NAME=ls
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

"$PISH_ROOT/bin/ls" "$tmp/base/zeta" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/base/zeta" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls file prints operand"; else not_ok "ls file prints operand"; fi

"$PISH_ROOT/bin/ls" -a "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
printf ".\n..\n.hidden\nalpha\nzeta\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -a includes dot entries sorted"; else not_ok "ls -a includes dot entries sorted"; fi

mkdir "$tmp/-dashdir"
printf "x\n" >"$tmp/-dashdir/x"
"$PISH_ROOT/bin/ls" -- "$tmp/-dashdir" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "x\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -- allows option-looking directory"; else not_ok "ls -- allows option-looking directory"; fi

check_status_stderr "ls rejects unknown option" 2 "$PISH_ROOT/bin/ls" -l

printf "ok\n" >"$tmp/good"
"$PISH_ROOT/bin/ls" "$tmp/missing" "$tmp/good" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/good" >"$tmp/want"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then ok "ls missing operand reports and continues"; else not_ok "ls missing operand reports and continues"; fi

mkdir "$tmp/d1" "$tmp/d2"
printf "b\n" >"$tmp/d1/b"
printf "a\n" >"$tmp/d2/a"
"$PISH_ROOT/bin/ls" "$tmp/d2" "$tmp/d1" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s:\nb\n\n%s:\na\n" "$tmp/d1" "$tmp/d2" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls multiple directories use sorted headers and blank separation"; else not_ok "ls multiple directories use sorted headers and blank separation"; fi

"$PISH_ROOT/bin/ls" "$tmp/good" "$tmp/d1" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n\n%s:\nb\n" "$tmp/good" "$tmp/d1" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls file operands print before directory contents"; else not_ok "ls file operands print before directory contents"; fi

check_dev_full "ls reports stdout failure" 1 "$PISH_ROOT/bin/ls" "$tmp/good"

finish
