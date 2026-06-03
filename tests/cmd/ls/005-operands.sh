#!/bin/sh

PISH_TEST_NAME=ls-operands
. "$PISH_TEST_LIB"

mkdir "$tmp/base"

"$PISH_ROOT/bin/ls" -d "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/base" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -d prints directory operand"; else not_ok "ls -d prints directory operand"; fi

(
	cd "$tmp/base" || exit 1
	"$PISH_ROOT/bin/ls" -d >"$tmp/out" 2>"$tmp/err"
)
got=$?
printf ".\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -d with no operands prints dot"; else not_ok "ls -d with no operands prints dot"; fi

"$PISH_ROOT/bin/ls" -ad "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/base" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -ad does not read directory entries"; else not_ok "ls -ad does not read directory entries"; fi

mkdir "$tmp/-dashdir"
printf "x\n" >"$tmp/-dashdir/x"
"$PISH_ROOT/bin/ls" -- "$tmp/-dashdir" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "x\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -- allows option-looking directory"; else not_ok "ls -- allows option-looking directory"; fi

printf "ok\n" >"$tmp/good"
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

"$PISH_ROOT/bin/ls" -d "$tmp/d1" "$tmp/good" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n%s\n" "$tmp/d1" "$tmp/good" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -d sorts directories with file operands without headers"; else not_ok "ls -d sorts directories with file operands without headers"; fi

finish
