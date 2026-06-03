#!/bin/bash

PISH_TEST_NAME=head
. "$PISH_TEST_LIB"

printf "1\n2\n3\n4\n5\n6\n7\n8\n9\n10\n11\n" >"$tmp/a"
printf "x\ny\n" >"$tmp/b"
printf "dash\n" >"$tmp/-n"

check_stdout "head default ten lines" "1
2
3
4
5
6
7
8
9
10
" "$PISH_ROOT/bin/head" "$tmp/a"
check_stdout "head -n separate" "1
2
" "$PISH_ROOT/bin/head" -n 2 "$tmp/a"
check_stdout "head -n attached" "1
2
3
" "$PISH_ROOT/bin/head" -n3 "$tmp/a"
check_stdout "head -n0 prints nothing" "" "$PISH_ROOT/bin/head" -n0 "$tmp/a"
check_stdout "head multiple files concatenate without headers" "1
x
" "$PISH_ROOT/bin/head" -n1 "$tmp/a" "$tmp/b"
check_stdout "head -- allows option-looking filename" "dash
" "$PISH_ROOT/bin/head" -- "$tmp/-n"

printf "s1\ns2\n" | "$PISH_ROOT/bin/head" -n 1 >"$tmp/out" 2>"$tmp/err"
printf "s1\n" >"$tmp/want"
if cmp -s "$tmp/out" "$tmp/want"; then ok "head reads stdin"; else not_ok "head reads stdin"; fi

check_status_stderr "head rejects nonnumeric count" 2 "$PISH_ROOT/bin/head" -n x "$tmp/a"
check_status_stderr "head rejects negative count" 2 "$PISH_ROOT/bin/head" -n -1 "$tmp/a"
check_status_stderr "head rejects signed positive count" 2 "$PISH_ROOT/bin/head" -n +1 "$tmp/a"
check_status_stderr "head rejects whitespace count" 2 "$PISH_ROOT/bin/head" -n " 1" "$tmp/a"
check_status_stderr "head rejects old-style count" 2 "$PISH_ROOT/bin/head" -1 "$tmp/a"

"$PISH_ROOT/bin/head" -n1 "$tmp/missing" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "x\n" >"$tmp/want"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then
	ok "head continues after missing input"
else
	not_ok "head continues after missing input"
fi

check_dev_full "head reports stdout failure" 1 "$PISH_ROOT/bin/head" -n1 "$tmp/a"

finish
