#!/bin/sh

PISH_TEST_NAME=rm-force
. "$PISH_TEST_LIB"

check_empty_output "rm -f ignores missing file" 0 \
	"$PISH_ROOT/bin/rm" -f "$tmp/missing"

check_empty_output "rm -f with no operands succeeds" 0 \
	"$PISH_ROOT/bin/rm" -f

make_file "$tmp/a" "a
"
check_empty_output "rm -f removes existing file" 0 \
	"$PISH_ROOT/bin/rm" -f "$tmp/a"
if test ! -e "$tmp/a"; then ok "rm -f removed existing file"; else not_ok "rm -f removed existing file"; fi

make_file "$tmp/keep" "keep
"
"$PISH_ROOT/bin/rm" -f "$tmp/missing" "$tmp/keep" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/keep" && test ! -s "$tmp/out" && test ! -s "$tmp/err"; then
	ok "rm -f ignores missing operand while removing later file"
else
	not_ok "rm -f ignores missing operand while removing later file"
fi

finish
