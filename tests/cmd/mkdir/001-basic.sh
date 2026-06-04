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

check_empty_output "mkdir -p creates parent chain" 0 \
	"$PISH_ROOT/bin/mkdir" -p "$tmp/p/a/b"
if test -d "$tmp/p/a/b"; then ok "mkdir -p parent chain exists"; else not_ok "mkdir -p parent chain exists"; fi

check_empty_output "mkdir -p accepts trailing slash" 0 \
	"$PISH_ROOT/bin/mkdir" -p "$tmp/slash/a/b/"
if test -d "$tmp/slash/a/b"; then ok "mkdir -p trailing slash directory exists"; else not_ok "mkdir -p trailing slash directory exists"; fi

check_empty_output "mkdir -p accepts repeated slashes" 0 \
	"$PISH_ROOT/bin/mkdir" -p "$tmp/double//a//b"
if test -d "$tmp/double/a/b"; then ok "mkdir -p repeated slash directory exists"; else not_ok "mkdir -p repeated slash directory exists"; fi

check_empty_output "mkdir -p -- allows option-looking directory" 0 \
	"$PISH_ROOT/bin/mkdir" -p -- "$tmp/-p/a"
if test -d "$tmp/-p/a"; then ok "mkdir -p option-looking directory exists"; else not_ok "mkdir -p option-looking directory exists"; fi

check_empty_output "mkdir -p accepts existing directory" 0 \
	"$PISH_ROOT/bin/mkdir" -p "$tmp/p/a/b"

check_empty_output "mkdir -p creates multiple parent chains" 0 \
	"$PISH_ROOT/bin/mkdir" -p "$tmp/m1/a" "$tmp/m2/b"
if test -d "$tmp/m1/a" && test -d "$tmp/m2/b"; then
	ok "mkdir -p multiple parent chains exist"
else
	not_ok "mkdir -p multiple parent chains exist"
fi

finish
