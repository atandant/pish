#!/bin/sh

PISH_TEST_NAME=basename-basic
. "$PISH_TEST_LIB"

want_text "$tmp/want" "file
"
check_stdout_file "basename simple" 0 "$tmp/want" "$PISH_ROOT/bin/basename" /tmp/file

want_text "$tmp/want" "file
"
check_stdout_file "basename strips trailing slashes" 0 "$tmp/want" "$PISH_ROOT/bin/basename" /tmp/file///

want_text "$tmp/want" "/
"
check_stdout_file "basename all slashes" 0 "$tmp/want" "$PISH_ROOT/bin/basename" ///

want_text "$tmp/want" ".
"
check_stdout_file "basename empty path" 0 "$tmp/want" "$PISH_ROOT/bin/basename" ""

want_text "$tmp/want" "--
"
check_stdout_file "basename treats -- as operand" 0 "$tmp/want" "$PISH_ROOT/bin/basename" --

finish
