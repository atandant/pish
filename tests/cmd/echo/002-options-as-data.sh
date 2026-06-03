#!/bin/sh

PISH_TEST_NAME=echo-options-as-data
. "$PISH_TEST_LIB"

want_text "$tmp/want" "hello"
check_stdout_file "echo exact -n suppresses newline" 0 "$tmp/want" "$PISH_ROOT/bin/echo" -n hello

want_text "$tmp/want" ""
check_stdout_file "echo bare -n writes nothing" 0 "$tmp/want" "$PISH_ROOT/bin/echo" -n

want_text "$tmp/want" "-n hello"
check_stdout_file "echo second -n is literal" 0 "$tmp/want" "$PISH_ROOT/bin/echo" -n -n hello

want_text "$tmp/want" "-nn hello
"
check_stdout_file "echo -nn is literal" 0 "$tmp/want" "$PISH_ROOT/bin/echo" -nn hello

want_text "$tmp/want" "-- hello
"
check_stdout_file "echo -- is literal" 0 "$tmp/want" "$PISH_ROOT/bin/echo" -- hello

want_text "$tmp/want" "a\\nb
"
check_stdout_file "echo escapes are literal" 0 "$tmp/want" "$PISH_ROOT/bin/echo" 'a\nb'

want_text "$tmp/want" "-e a\\nb
"
check_stdout_file "echo -e is literal" 0 "$tmp/want" "$PISH_ROOT/bin/echo" -e 'a\nb'

finish
