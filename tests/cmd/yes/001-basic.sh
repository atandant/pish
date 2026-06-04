#!/bin/sh

PISH_TEST_NAME=yes-basic
. "$PISH_TEST_LIB"

"$PISH_ROOT/bin/yes" | "$PISH_ROOT/bin/head" -n 3 >"$tmp/out" 2>"$tmp/err"
want_text "$tmp/want" "y
y
y
"
assert_cmp "yes writes default text repeatedly" "$tmp/out" "$tmp/want"

"$PISH_ROOT/bin/yes" one two | "$PISH_ROOT/bin/head" -n 2 >"$tmp/out" 2>"$tmp/err"
want_text "$tmp/want" "one two
one two
"
assert_cmp "yes joins operands with spaces" "$tmp/out" "$tmp/want"

"$PISH_ROOT/bin/yes" -- -n | "$PISH_ROOT/bin/head" -n 1 >"$tmp/out" 2>"$tmp/err"
want_text "$tmp/want" "-- -n
"
assert_cmp "yes treats option-looking operands literally" "$tmp/out" "$tmp/want"

"$PISH_ROOT/bin/yes" "" | "$PISH_ROOT/bin/head" -n 2 >"$tmp/out" 2>"$tmp/err"
want_text "$tmp/want" "

"
assert_cmp "yes accepts an empty operand" "$tmp/out" "$tmp/want"

check_dev_full "yes reports stdout failure" 1 "$PISH_ROOT/bin/yes" y

finish
