#!/bin/sh

PISH_TEST_NAME=cat-stdin
. "$PISH_TEST_LIB"

make_file "$tmp/stdin" "stdin
"
want_text "$tmp/want" "stdin
"
check_stdin_stdout_file "cat copies stdin with no operands" 0 "$tmp/stdin" "$tmp/want" "$PISH_ROOT/bin/cat"

make_file "$tmp/a" "abc
"
make_file "$tmp/b" "def
"
make_file "$tmp/stdin" "middle
"
want_text "$tmp/want" "abc
middle
def
"
check_stdin_stdout_file "cat handles stdin operand in order" 0 "$tmp/stdin" "$tmp/want" "$PISH_ROOT/bin/cat" "$tmp/a" - "$tmp/b"

want_text "$tmp/want" "middle
"
check_stdin_stdout_file "cat repeated stdin operand reaches EOF" 0 "$tmp/stdin" "$tmp/want" "$PISH_ROOT/bin/cat" - -

finish
