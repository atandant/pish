#!/bin/sh

PISH_TEST_NAME=tee-operands
. "$PISH_TEST_LIB"

make_file "$tmp/in" "dash
"
want_text "$tmp/want" "dash
"

check_stdin_stdout_file "tee -- allows option-looking filename" 0 "$tmp/in" "$tmp/want" \
	"$PISH_ROOT/bin/tee" -- "$tmp/-a"
assert_cmp "tee wrote option-looking filename" "$tmp/-a" "$tmp/want"

mkdir "$tmp/listdir"
make_file "$tmp/listdir/alpha" "a"
make_file "$tmp/listdir/zeta" "z"
"$PISH_ROOT/bin/ls" "$tmp/listdir" | "$PISH_ROOT/bin/tee" "$tmp/list.out" >"$tmp/stdout" 2>"$tmp/err"
got=$?
want_text "$tmp/want" "alpha
zeta
"
if test "$got" -eq 0 && cmp -s "$tmp/stdout" "$tmp/want" && cmp -s "$tmp/list.out" "$tmp/want" && test ! -s "$tmp/err"; then
	ok "tee captures pish ls output while preserving stdout"
else
	not_ok "tee captures pish ls output while preserving stdout"
fi

finish
