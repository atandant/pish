#!/bin/sh

PISH_TEST_NAME=wc-errors
. "$PISH_TEST_LIB"

make_file "$tmp/a" "one two
three
"
make_file "$tmp/b" "four
five six
"

check_status_stderr "wc rejects unknown option" 2 "$PISH_ROOT/bin/wc" -m

"$PISH_ROOT/bin/wc" "$tmp/a" "$tmp/missing" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
want_text "$tmp/want" "2 3 14 $tmp/a
2 3 14 $tmp/b
4 6 28 total
"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then
	ok "wc continues and totals after missing input"
else
	not_ok "wc continues and totals after missing input"
fi

check_dev_full "wc reports stdout failure" 1 "$PISH_ROOT/bin/wc" "$tmp/a"

finish
