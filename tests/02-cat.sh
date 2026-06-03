#!/bin/bash

PISH_TEST_NAME=cat
. "$PISH_TEST_LIB"

printf "abc\n" >"$tmp/a"
printf "def\n" >"$tmp/b"
printf "dash\n" >"$tmp/-n"

check_stdout "cat copies files in order" "abc
def
" "$PISH_ROOT/bin/cat" "$tmp/a" "$tmp/b"

printf "stdin\n" | "$PISH_ROOT/bin/cat" >"$tmp/out" 2>"$tmp/err"
printf "stdin\n" >"$tmp/want"
if cmp -s "$tmp/out" "$tmp/want"; then ok "cat copies stdin with no operands"; else not_ok "cat copies stdin with no operands"; fi

printf "middle\n" | "$PISH_ROOT/bin/cat" "$tmp/a" - "$tmp/b" >"$tmp/out" 2>"$tmp/err"
printf "abc\nmiddle\ndef\n" >"$tmp/want"
if cmp -s "$tmp/out" "$tmp/want"; then ok "cat handles stdin operand in order"; else not_ok "cat handles stdin operand in order"; fi

check_stdout "cat -- allows option-looking filename" "dash
" "$PISH_ROOT/bin/cat" -- "$tmp/-n"
check_status_stderr "cat rejects unknown option" 2 "$PISH_ROOT/bin/cat" -n

"$PISH_ROOT/bin/cat" "$tmp/missing" "$tmp/a" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "abc\n" >"$tmp/want"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then
	ok "cat continues after missing input"
else
	not_ok "cat continues after missing input"
fi

check_dev_full "cat reports stdout failure" 1 "$PISH_ROOT/bin/cat" "$tmp/a"

finish
