#!/bin/bash

PISH_TEST_NAME=diagnostics
. "$PISH_TEST_LIB"

"$PISH_ROOT/bin/cat" "$tmp/missing" >"$tmp/out" 2>"$tmp/err"
IFS= read -r line <"$tmp/err"
case "$line" in
cat:*) ok "cat diagnostic starts with program name" ;;
*) not_ok "cat diagnostic starts with program name" ;;
esac

"$PISH_ROOT/bin/mkdir" >"$tmp/out" 2>"$tmp/err"
IFS= read -r line <"$tmp/err"
case "$line" in
mkdir:*) ok "mkdir diagnostic starts with program name" ;;
*) not_ok "mkdir diagnostic starts with program name" ;;
esac

"$PISH_ROOT/bin/rm" >"$tmp/out" 2>"$tmp/err"
IFS= read -r line <"$tmp/err"
case "$line" in
rm:*) ok "rm diagnostic starts with program name" ;;
*) not_ok "rm diagnostic starts with program name" ;;
esac

finish
