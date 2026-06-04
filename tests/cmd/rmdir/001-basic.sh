#!/bin/sh

PISH_TEST_NAME=rmdir-basic
. "$PISH_TEST_LIB"

mkdir "$tmp/one" "$tmp/a" "$tmp/b" "$tmp/-x"

check_empty_output "rmdir removes one directory" 0 \
	"$PISH_ROOT/bin/rmdir" "$tmp/one"
if test ! -e "$tmp/one"; then ok "single directory is gone"; else not_ok "single directory is gone"; fi

check_empty_output "rmdir removes multiple directories" 0 \
	"$PISH_ROOT/bin/rmdir" "$tmp/a" "$tmp/b"
if test ! -e "$tmp/a" && test ! -e "$tmp/b"; then
	ok "multiple directories are gone"
else
	not_ok "multiple directories are gone"
fi

check_empty_output "rmdir -- allows option-looking directory" 0 \
	"$PISH_ROOT/bin/rmdir" -- "$tmp/-x"
if test ! -e "$tmp/-x"; then ok "option-looking directory is gone"; else not_ok "option-looking directory is gone"; fi

finish
