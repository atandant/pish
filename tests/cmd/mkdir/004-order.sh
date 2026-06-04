#!/bin/sh

PISH_TEST_NAME=mkdir-order
. "$PISH_TEST_LIB"

check_empty_output "mkdir -p -m accepts mode after -p" 0 \
	"$PISH_ROOT/bin/mkdir" -p -m 700 "$tmp/p/a/b"
if test -d "$tmp/p/a/b"; then ok "mkdir -p -m nested directory exists"; else not_ok "mkdir -p -m nested directory exists"; fi

check_empty_output "mkdir -m -p accepts mode before -p" 0 \
	"$PISH_ROOT/bin/mkdir" -m 755 -p "$tmp/q/a/b"
if test -d "$tmp/q/a/b"; then ok "mkdir -m -p nested directory exists"; else not_ok "mkdir -m -p nested directory exists"; fi

finish
