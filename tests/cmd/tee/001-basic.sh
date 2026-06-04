#!/bin/sh

PISH_TEST_NAME=tee-basic
. "$PISH_TEST_LIB"

make_file "$tmp/in" "tee data
"
want_text "$tmp/want" "tee data
"

check_stdin_stdout_file "tee copies stdin to stdout with no files" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/tee"

check_stdin_stdout_file "tee writes stdout and one file" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/tee" "$tmp/a"
assert_cmp "tee output file matches stdin" "$tmp/a" "$tmp/want"

check_stdin_stdout_file "tee writes stdout and multiple files" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/tee" "$tmp/b" "$tmp/c"
assert_cmp "tee first output file matches stdin" "$tmp/b" "$tmp/want"
assert_cmp "tee second output file matches stdin" "$tmp/c" "$tmp/want"

finish
