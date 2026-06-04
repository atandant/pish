#!/bin/sh

PISH_TEST_NAME=touch-basic
. "$PISH_TEST_LIB"

check_empty_output "touch creates one file" 0 \
	"$PISH_ROOT/bin/touch" "$tmp/one"
if test -f "$tmp/one"; then ok "created file exists"; else not_ok "created file exists"; fi

check_empty_output "touch creates multiple files" 0 \
	"$PISH_ROOT/bin/touch" "$tmp/a" "$tmp/b"
if test -f "$tmp/a" && test -f "$tmp/b"; then
	ok "multiple created files exist"
else
	not_ok "multiple created files exist"
fi

check_empty_output "touch -c skips missing file" 0 \
	"$PISH_ROOT/bin/touch" -c "$tmp/missing"
if test ! -e "$tmp/missing"; then ok "touch -c did not create missing file"; else not_ok "touch -c did not create missing file"; fi

make_file "$tmp/later" "later
"
check_empty_output "touch -c skips missing and processes later operand" 0 \
	"$PISH_ROOT/bin/touch" -c "$tmp/missing-again" "$tmp/later"
want_text "$tmp/want-later" "later
"
assert_cmp "touch -c later operand contents remain" "$tmp/later" "$tmp/want-later"
if test ! -e "$tmp/missing-again"; then ok "touch -c did not create missing earlier operand"; else not_ok "touch -c did not create missing earlier operand"; fi

make_file "$tmp/a" "keep
"
check_empty_output "touch preserves existing file contents" 0 \
	"$PISH_ROOT/bin/touch" "$tmp/a"
want_text "$tmp/want" "keep
"
assert_cmp "existing file contents remain" "$tmp/a" "$tmp/want"

check_empty_output "touch -c accepts existing file" 0 \
	"$PISH_ROOT/bin/touch" -c "$tmp/a"
assert_cmp "touch -c keeps existing contents" "$tmp/a" "$tmp/want"

mkdir "$tmp/dir"
check_empty_output "touch updates directory operand" 0 \
	"$PISH_ROOT/bin/touch" "$tmp/dir"
if test -d "$tmp/dir"; then ok "directory operand remains directory"; else not_ok "directory operand remains directory"; fi

finish
