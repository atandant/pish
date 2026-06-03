#!/bin/sh

PISH_TEST_NAME=echo-basic
. "$PISH_TEST_LIB"

want_text "$tmp/want" "
"
check_stdout_file "echo empty writes newline" 0 "$tmp/want" "$PISH_ROOT/bin/echo"

want_text "$tmp/want" "hello world
"
check_stdout_file "echo separates operands" 0 "$tmp/want" "$PISH_ROOT/bin/echo" hello world

finish
