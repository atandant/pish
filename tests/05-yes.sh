#!/bin/bash

PISH_TEST_NAME=yes
. "$PISH_TEST_LIB"

"$PISH_ROOT/bin/yes" | "$PISH_ROOT/bin/head" -n 3 >"$tmp/out" 2>"$tmp/err"
printf "y\ny\ny\n" >"$tmp/want"
if cmp -s "$tmp/out" "$tmp/want"; then ok "yes default text"; else not_ok "yes default text"; fi

"$PISH_ROOT/bin/yes" one two | "$PISH_ROOT/bin/head" -n 2 >"$tmp/out" 2>"$tmp/err"
printf "one two\none two\n" >"$tmp/want"
if cmp -s "$tmp/out" "$tmp/want"; then ok "yes joins operands with spaces"; else not_ok "yes joins operands with spaces"; fi

"$PISH_ROOT/bin/yes" -- -n | "$PISH_ROOT/bin/head" -n 1 >"$tmp/out" 2>"$tmp/err"
printf -- "-- -n\n" >"$tmp/want"
if cmp -s "$tmp/out" "$tmp/want"; then ok "yes treats option-looking operands literally"; else not_ok "yes treats option-looking operands literally"; fi

check_dev_full "yes reports stdout failure" 1 "$PISH_ROOT/bin/yes" y

finish
