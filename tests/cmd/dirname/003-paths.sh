#!/bin/sh

PISH_TEST_NAME=dirname-paths
. "$PISH_TEST_LIB"

want_text "$tmp/want" "/
"
check_stdout_file "dirname absolute file path" 0 "$tmp/want" \
	"$PISH_ROOT/bin/dirname" /foo

want_text "$tmp/want" "a
"
check_stdout_file "dirname relative nested path" 0 "$tmp/want" \
	"$PISH_ROOT/bin/dirname" a/b

want_text "$tmp/want" "/
"
check_stdout_file "dirname repeated leading slashes" 0 "$tmp/want" \
	"$PISH_ROOT/bin/dirname" //foo

want_text "$tmp/want" ".
"
check_stdout_file "dirname bare name with trailing slash" 0 "$tmp/want" \
	"$PISH_ROOT/bin/dirname" a/

finish
