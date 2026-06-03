#!/bin/sh

PISH_TEST_NAME=cat-files
. "$PISH_TEST_LIB"

make_file "$tmp/a" "abc
"
make_file "$tmp/b" "def
"
want_text "$tmp/want" "abc
def
"
check_stdout_file "cat copies files in order" 0 "$tmp/want" "$PISH_ROOT/bin/cat" "$tmp/a" "$tmp/b"

finish
