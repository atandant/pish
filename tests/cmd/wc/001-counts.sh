#!/bin/sh

PISH_TEST_NAME=wc-counts
. "$PISH_TEST_LIB"

make_file "$tmp/a" "one two
three
"
make_file "$tmp/b" "four
five six
"
make_file "$tmp/empty" ""
make_file "$tmp/nonl" "abc def"
printf ' \t\n' >"$tmp/space"

want_text "$tmp/want" "2 3 14 $tmp/a
"
check_stdout_file "wc default file counts" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" "$tmp/a"

want_text "$tmp/want" "2 $tmp/a
"
check_stdout_file "wc counts lines only" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" -l "$tmp/a"

want_text "$tmp/want" "3 $tmp/a
"
check_stdout_file "wc counts words only" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" -w "$tmp/a"

want_text "$tmp/want" "14 $tmp/a
"
check_stdout_file "wc counts bytes only" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" -c "$tmp/a"

want_text "$tmp/want" "0 0 0 $tmp/empty
"
check_stdout_file "wc reports zero counts for empty file" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" "$tmp/empty"

want_text "$tmp/want" "0 2 7 $tmp/nonl
"
check_stdout_file "wc counts file without final newline" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" "$tmp/nonl"

want_text "$tmp/want" "1 0 3 $tmp/space
"
check_stdout_file "wc counts whitespace-only file without words" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" "$tmp/space"

want_text "$tmp/want" "2 3 14 $tmp/a
2 3 14 $tmp/b
4 6 28 total
"
check_stdout_file "wc totals multiple files" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" "$tmp/a" "$tmp/b"

want_text "$tmp/want" "2 14 $tmp/a
2 14 $tmp/b
4 28 total
"
check_stdout_file "wc selected-count totals multiple files" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" -lc "$tmp/a" "$tmp/b"

finish
