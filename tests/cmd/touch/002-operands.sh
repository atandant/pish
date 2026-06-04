#!/bin/sh

PISH_TEST_NAME=touch-operands
. "$PISH_TEST_LIB"

check_empty_output "touch -- allows option-looking file" 0 \
	"$PISH_ROOT/bin/touch" -- "$tmp/-a"
if test -f "$tmp/-a"; then ok "option-looking file exists"; else not_ok "option-looking file exists"; fi

check_empty_output "touch -c -- allows option-looking file" 0 \
	"$PISH_ROOT/bin/touch" -c -- "$tmp/-c"
if test ! -e "$tmp/-c"; then ok "touch -c -- skipped missing option-looking file"; else not_ok "touch -c -- skipped missing option-looking file"; fi

make_file "$tmp/plain" "plain
"
check_empty_output "touch accepts repeated existing operands" 0 \
	"$PISH_ROOT/bin/touch" "$tmp/plain" "$tmp/plain"
want_text "$tmp/want" "plain
"
assert_cmp "repeated existing operand keeps contents" "$tmp/plain" "$tmp/want"

finish
