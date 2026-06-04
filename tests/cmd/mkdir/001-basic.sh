#!/bin/sh

PISH_TEST_NAME=mkdir-basic
. "$PISH_TEST_LIB"

check_empty_output "mkdir creates one directory" 0 \
	"$PISH_ROOT/bin/mkdir" "$tmp/one"
if test -d "$tmp/one"; then ok "created directory exists"; else not_ok "created directory exists"; fi

check_empty_output "mkdir creates multiple directories" 0 \
	"$PISH_ROOT/bin/mkdir" "$tmp/a" "$tmp/b"
if test -d "$tmp/a" && test -d "$tmp/b"; then
	ok "multiple created directories exist"
else
	not_ok "multiple created directories exist"
fi

check_empty_output "mkdir -- allows option-looking directory" 0 \
	"$PISH_ROOT/bin/mkdir" -- "$tmp/-m"
if test -d "$tmp/-m"; then ok "option-looking directory exists"; else not_ok "option-looking directory exists"; fi

finish
