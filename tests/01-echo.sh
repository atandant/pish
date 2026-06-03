#!/bin/bash

PISH_TEST_NAME=echo
. "$PISH_TEST_LIB"

check_stdout "echo empty writes newline" "
" "$PISH_ROOT/bin/echo"
check_stdout "echo separates operands" "hello world
" "$PISH_ROOT/bin/echo" hello world
check_stdout "echo exact -n suppresses newline" "hello" "$PISH_ROOT/bin/echo" -n hello
check_stdout "echo bare -n writes nothing" "" "$PISH_ROOT/bin/echo" -n
check_stdout "echo second -n is literal" "-n hello" "$PISH_ROOT/bin/echo" -n -n hello
check_stdout "echo -nn is literal" "-nn hello
" "$PISH_ROOT/bin/echo" -nn hello
check_stdout "echo -- is literal" "-- hello
" "$PISH_ROOT/bin/echo" -- hello
check_stdout "echo escapes are literal" "a\\nb
" "$PISH_ROOT/bin/echo" 'a\nb'
check_stdout "echo -e is literal" "-e a\\nb
" "$PISH_ROOT/bin/echo" -e 'a\nb'
check_dev_full "echo reports stdout failure" 1 "$PISH_ROOT/bin/echo" hello

finish
