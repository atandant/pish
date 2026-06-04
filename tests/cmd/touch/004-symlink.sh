#!/bin/sh

PISH_TEST_NAME=touch-symlink
. "$PISH_TEST_LIB"

make_file "$tmp/target" "keep
"
ln -s "$tmp/target" "$tmp/link"

check_empty_output "touch follows symlink operand" 0 \
	"$PISH_ROOT/bin/touch" "$tmp/link"
want_text "$tmp/want" "keep
"
assert_cmp "touch updates symlink target contents" "$tmp/target" "$tmp/want"

check_empty_output "touch -c follows existing symlink operand" 0 \
	"$PISH_ROOT/bin/touch" -c "$tmp/link"
assert_cmp "touch -c keeps symlink target contents" "$tmp/target" "$tmp/want"

finish
