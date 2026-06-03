#!/bin/bash

PISH_TEST_NAME=wc
. "$PISH_TEST_LIB"

printf "one two\nthree\n" >"$tmp/a"
printf "four\nfive six\n" >"$tmp/b"
printf "dash\n" >"$tmp/-l"

check_stdout "wc default file counts" "2 3 14 $tmp/a
" "$PISH_ROOT/bin/wc" "$tmp/a"
check_stdout "wc combined options" "2 3 $tmp/a
" "$PISH_ROOT/bin/wc" -lw "$tmp/a"
check_stdout "wc attached options reordered by option order" "2 14 $tmp/a
" "$PISH_ROOT/bin/wc" -cl "$tmp/a"

printf "one two\nthree\n" | "$PISH_ROOT/bin/wc" -c >"$tmp/out" 2>"$tmp/err"
printf "14\n" >"$tmp/want"
if cmp -s "$tmp/out" "$tmp/want"; then ok "wc reads stdin"; else not_ok "wc reads stdin"; fi

check_stdout "wc -- allows option-looking filename" "1 1 5 $tmp/-l
" "$PISH_ROOT/bin/wc" -- "$tmp/-l"
check_status_stderr "wc rejects unknown option" 2 "$PISH_ROOT/bin/wc" -m

"$PISH_ROOT/bin/wc" "$tmp/a" "$tmp/missing" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "2 3 14 $tmp/a\n2 3 14 $tmp/b\n4 6 28 total\n" >"$tmp/want"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then
	ok "wc continues and totals after missing input"
else
	not_ok "wc continues and totals after missing input"
fi

check_dev_full "wc reports stdout failure" 1 "$PISH_ROOT/bin/wc" "$tmp/a"

finish
