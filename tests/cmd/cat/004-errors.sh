#!/bin/sh

PISH_TEST_NAME=cat-errors
. "$PISH_TEST_LIB"

make_file "$tmp/a" "abc
"
want_text "$tmp/want" "abc
"
check_stdout_file_stderr "cat continues after missing input" 1 "$tmp/want" "$PISH_ROOT/bin/cat" "$tmp/missing" "$tmp/a"

check_dev_full "cat reports stdout failure" 1 "$PISH_ROOT/bin/cat" "$tmp/a"

finish
