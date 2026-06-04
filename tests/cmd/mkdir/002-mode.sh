#!/bin/sh

PISH_TEST_NAME=mkdir-mode
. "$PISH_TEST_LIB"

check_empty_output "mkdir accepts octal mode" 0 \
	"$PISH_ROOT/bin/mkdir" -m 700 "$tmp/mode"
if test -d "$tmp/mode"; then ok "mode directory exists"; else not_ok "mode directory exists"; fi

check_empty_output "mkdir accepts octal mode with leading zero" 0 \
	"$PISH_ROOT/bin/mkdir" -m 0755 "$tmp/lead0"
if test -d "$tmp/lead0"; then ok "leading-zero mode directory exists"; else not_ok "leading-zero mode directory exists"; fi

check_empty_output "mkdir accepts octal mode with multiple leading zeros" 0 \
	"$PISH_ROOT/bin/mkdir" -m 00700 "$tmp/lead00"
if test -d "$tmp/lead00"; then ok "multiple-leading-zero mode directory exists"; else not_ok "multiple-leading-zero mode directory exists"; fi

check_empty_output "mkdir accepts bare zero mode" 0 \
	"$PISH_ROOT/bin/mkdir" -m 0 "$tmp/zero"
if test -d "$tmp/zero"; then ok "bare-zero mode directory exists"; else not_ok "bare-zero mode directory exists"; fi

check_empty_output "mkdir -p accepts mode for nested directory" 0 \
	"$PISH_ROOT/bin/mkdir" -p -m 700 "$tmp/p/a/b"
if test -d "$tmp/p/a/b"; then ok "mkdir -p mode nested directory exists"; else not_ok "mkdir -p mode nested directory exists"; fi

check_empty_output "mkdir -p handles restrictive final mode" 0 \
	"$PISH_ROOT/bin/mkdir" -p -m 0 "$tmp/restrict/a/b"
if test -d "$tmp/restrict/a/b"; then ok "mkdir -p restrictive final directory exists"; else not_ok "mkdir -p restrictive final directory exists"; fi

finish
