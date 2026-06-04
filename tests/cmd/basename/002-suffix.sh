#!/bin/sh

PISH_TEST_NAME=basename-suffix
. "$PISH_TEST_LIB"

want_text "$tmp/want" "file
"
check_stdout_file "basename suffix" 0 "$tmp/want" "$PISH_ROOT/bin/basename" /tmp/file.c .c

want_text "$tmp/want" "file
"
check_stdout_file "basename does not remove whole name as suffix" 0 "$tmp/want" "$PISH_ROOT/bin/basename" file file

finish
