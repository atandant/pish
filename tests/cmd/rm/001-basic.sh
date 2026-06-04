#!/bin/sh

PISH_TEST_NAME=rm-basic
. "$PISH_TEST_LIB"

make_file "$tmp/one" "one
"
check_empty_output "rm removes one file" 0 \
	"$PISH_ROOT/bin/rm" "$tmp/one"
if test ! -e "$tmp/one"; then ok "single file is gone"; else not_ok "single file is gone"; fi

make_file "$tmp/a" "a
"
make_file "$tmp/b" "b
"
check_empty_output "rm removes multiple files" 0 \
	"$PISH_ROOT/bin/rm" "$tmp/a" "$tmp/b"
if test ! -e "$tmp/a" && test ! -e "$tmp/b"; then
	ok "multiple files are gone"
else
	not_ok "multiple files are gone"
fi

make_file "$tmp/empty" ""
check_empty_output "rm removes empty regular file" 0 \
	"$PISH_ROOT/bin/rm" "$tmp/empty"
if test ! -e "$tmp/empty"; then ok "empty file is gone"; else not_ok "empty file is gone"; fi

finish
