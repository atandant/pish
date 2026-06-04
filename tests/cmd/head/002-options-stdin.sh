#!/bin/sh

PISH_TEST_NAME=head-options-stdin
. "$PISH_TEST_LIB"

make_file "$tmp/-n" "dash
"
make_file "$tmp/-c" "bytes
"
make_file "$tmp/in" "s1
s2
s3
"

want_text "$tmp/want" "dash
"
check_stdout_file "head -- allows option-looking filename" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -- "$tmp/-n"

want_text "$tmp/want" "by"
check_stdout_file "head -c -- allows option-looking filename" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -c2 -- "$tmp/-c"

want_text "$tmp/want" "s1
"
check_stdin_stdout_file "head reads stdin" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/head" -n 1

want_text "$tmp/want" "s1
s"
check_stdin_stdout_file "head -c reads stdin" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/head" -c 4

want_text "$tmp/want" "s1
s2
s3
"
check_stdin_stdout_file "head default reads stdin" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/head"

want_text "$tmp/want" ""
check_stdin_stdout_file "head -n0 consumes no stdin output" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/head" -n 0

want_text "$tmp/want" ""
check_stdin_stdout_file "head -c0 consumes no stdin output" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/head" -c 0

want_text "$tmp/want" "s1
"
check_stdin_stdout_file "head later -n overrides -c" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/head" -c 4 -n 1

want_text "$tmp/want" "s1"
check_stdin_stdout_file "head later -c overrides -n" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/head" -n 2 -c 2

finish
