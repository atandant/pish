#!/bin/sh

PISH_TEST_NAME=pwd-options-order
. "$PISH_TEST_LIB"

mkdir -p "$tmp/real/sub"
ln -s "$tmp/real" "$tmp/link"
cd "$tmp/link/sub" || exit 1

want_text "$tmp/logical" "$tmp/link/sub
"
want_text "$tmp/physical" "$tmp/real/sub
"

check_stdout_file "pwd -L prints logical PWD when valid" 0 "$tmp/logical" \
	env PWD="$tmp/link/sub" "$PISH_ROOT/bin/pwd" -L

check_stdout_file "pwd -P prints physical path" 0 "$tmp/physical" \
	env PWD="$tmp/link/sub" "$PISH_ROOT/bin/pwd" -P

check_stdout_file "pwd -PL uses logical when PWD is valid" 0 "$tmp/logical" \
	env PWD="$tmp/link/sub" "$PISH_ROOT/bin/pwd" -PL

check_stdout_file "pwd -LP uses physical when PWD is valid" 0 "$tmp/physical" \
	env PWD="$tmp/link/sub" "$PISH_ROOT/bin/pwd" -LP

finish
