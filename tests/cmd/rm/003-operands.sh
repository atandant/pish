#!/bin/sh

PISH_TEST_NAME=rm-operands
. "$PISH_TEST_LIB"

make_file "$tmp/-f" "dash
"
check_empty_output "rm -- allows option-looking file" 0 \
	"$PISH_ROOT/bin/rm" -- "$tmp/-f"
if test ! -e "$tmp/-f"; then ok "option-looking file is gone"; else not_ok "option-looking file is gone"; fi

make_file "$tmp/repeated" "repeat
"
"$PISH_ROOT/bin/rm" "$tmp/repeated" "$tmp/repeated" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test ! -e "$tmp/repeated" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "rm reports repeated missing operand after first removal"
else
	not_ok "rm reports repeated missing operand after first removal"
fi

finish
