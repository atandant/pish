#!/bin/sh

PISH_TEST_NAME=cat-empty
. "$PISH_TEST_LIB"

make_file "$tmp/empty" ""
want_text "$tmp/want" ""
check_stdout_file "cat copies empty file" 0 "$tmp/want" \
	"$PISH_ROOT/bin/cat" "$tmp/empty"

check_stdin_stdout_file "cat copies empty stdin with no operands" 0 "$tmp/empty" "$tmp/want" \
	"$PISH_ROOT/bin/cat" <"$tmp/empty"

make_file "$tmp/a" "a
"
make_file "$tmp/b" ""
want_text "$tmp/want" "a
"
check_stdout_file "cat empty file between non-empty files" 0 "$tmp/want" \
	"$PISH_ROOT/bin/cat" "$tmp/a" "$tmp/b"

finish
