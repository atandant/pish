#!/bin/sh

PISH_TEST_NAME=tee-append
. "$PISH_TEST_LIB"

make_file "$tmp/a" "old
"
make_file "$tmp/in" "new
"

want_text "$tmp/stdout-want" "new
"
check_stdin_stdout_file "tee -a writes new input to stdout" 0 "$tmp/in" "$tmp/stdout-want" \
	"$PISH_ROOT/bin/tee" -a "$tmp/a"

want_text "$tmp/file-want" "old
new
"
assert_cmp "tee -a appends to existing file" "$tmp/a" "$tmp/file-want"

make_file "$tmp/in2" "fresh
"
check_stdin_stdout_file "tee without -a truncates existing file" 0 "$tmp/in2" "$tmp/in2" \
	"$PISH_ROOT/bin/tee" "$tmp/a"
assert_cmp "tee truncated file matches new input" "$tmp/a" "$tmp/in2"

finish
