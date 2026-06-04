#!/bin/sh

PISH_TEST_NAME=wc-single-file
. "$PISH_TEST_LIB"

make_file "$tmp/a" "one two
three
"
make_file "$tmp/b" "four
"

want_text "$tmp/want" "2 3 14 $tmp/a
"
check_stdout_file "wc single file omits total line" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" "$tmp/a"

want_text "$tmp/want" "2 $tmp/a
"
check_stdout_file "wc single file with -l omits total line" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" -l "$tmp/a"

"$PISH_ROOT/bin/wc" "$tmp/a" "$tmp/missing" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
want_text "$tmp/want" "2 3 14 $tmp/a
1 1 5 $tmp/b
3 4 19 total
"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then
	ok "wc still prints total after partial failure with multiple files"
else
	not_ok "wc still prints total after partial failure with multiple files"
fi

finish
