#!/bin/sh

PISH_TEST_NAME=wc-options-stdin
. "$PISH_TEST_LIB"

make_file "$tmp/a" "one two
three
"
make_file "$tmp/in" "one  two
	three
"
make_file "$tmp/-l" "dash
"

want_text "$tmp/want" "2 3 $tmp/a
"
check_stdout_file "wc combined options" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" -lw "$tmp/a"

want_text "$tmp/want" "2 14 $tmp/a
"
check_stdout_file "wc attached options print in option order" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" -cl "$tmp/a"

want_text "$tmp/want" "2 3 14 $tmp/a
"
check_stdout_file "wc repeated options do not duplicate columns" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" -llwwcc "$tmp/a"

want_text "$tmp/want" "16
"
check_stdin_stdout_file "wc reads stdin" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/wc" -c

want_text "$tmp/want" "2 3
"
check_stdin_stdout_file "wc selected counts from stdin omit filename" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/wc" -lw

want_text "$tmp/want" "1 1 5 $tmp/-l
"
check_stdout_file "wc -- allows option-looking filename" 0 "$tmp/want" \
	"$PISH_ROOT/bin/wc" -- "$tmp/-l"

finish
