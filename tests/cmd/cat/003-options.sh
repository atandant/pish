#!/bin/sh

PISH_TEST_NAME=cat-options
. "$PISH_TEST_LIB"

make_file "$tmp/-n" "dash
"
want_text "$tmp/want" "dash
"
check_stdout_file "cat -- allows option-looking filename" 0 "$tmp/want" "$PISH_ROOT/bin/cat" -- "$tmp/-n"

check_status_stderr "cat rejects unknown option" 2 "$PISH_ROOT/bin/cat" -n

finish
