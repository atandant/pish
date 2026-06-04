#!/bin/sh

PISH_TEST_NAME=head-options
. "$PISH_TEST_LIB"

make_file "$tmp/a" "1
2
"

check_status_stderr "head rejects unknown option" 2 "$PISH_ROOT/bin/head" -q "$tmp/a"
check_status_stderr "head rejects unknown clustered option" 2 "$PISH_ROOT/bin/head" -nq 1 "$tmp/a"

finish
