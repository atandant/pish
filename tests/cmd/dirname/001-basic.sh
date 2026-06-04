#!/bin/sh

PISH_TEST_NAME=dirname-basic
. "$PISH_TEST_LIB"

want_text "$tmp/want" "/tmp
"
check_stdout_file "dirname simple" 0 "$tmp/want" "$PISH_ROOT/bin/dirname" /tmp/file

want_text "$tmp/want" ".
"
check_stdout_file "dirname no slash" 0 "$tmp/want" "$PISH_ROOT/bin/dirname" file

want_text "$tmp/want" "/
"
check_stdout_file "dirname root" 0 "$tmp/want" "$PISH_ROOT/bin/dirname" /

want_text "$tmp/want" "/tmp
"
check_stdout_file "dirname trailing slashes" 0 "$tmp/want" "$PISH_ROOT/bin/dirname" /tmp/file///

want_text "$tmp/want" ".
"
check_stdout_file "dirname empty path" 0 "$tmp/want" "$PISH_ROOT/bin/dirname" ""

want_text "$tmp/want" ".
"
check_stdout_file "dirname treats -- as operand" 0 "$tmp/want" "$PISH_ROOT/bin/dirname" --

finish
