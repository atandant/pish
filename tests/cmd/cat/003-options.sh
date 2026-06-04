#!/bin/sh

PISH_TEST_NAME=cat-options
. "$PISH_TEST_LIB"

make_file "$tmp/-n" "dash
"
make_file "$tmp/-u" "literal-u
"
want_text "$tmp/want" "dash
"
check_stdout_file "cat -- allows option-looking filename" 0 "$tmp/want" "$PISH_ROOT/bin/cat" -- "$tmp/-n"

make_file "$tmp/a" "a
"
want_text "$tmp/want" "a
"
check_stdout_file "cat -u is a no-op for files" 0 "$tmp/want" "$PISH_ROOT/bin/cat" -u "$tmp/a"

want_text "$tmp/want" "dash
"
check_stdout_file "cat -- keeps later -u-looking operand as filename" 0 "$tmp/want" "$PISH_ROOT/bin/cat" -u -- "$tmp/-n"

want_text "$tmp/want" "literal-u
"
check_stdout_file "cat -- allows literal -u filename" 0 "$tmp/want" "$PISH_ROOT/bin/cat" -- "$tmp/-u"

(
	cd "$tmp" || exit 1
	"$PISH_ROOT/bin/cat" -u -- -u >"$tmp/out" 2>"$tmp/err"
)
got=$?
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then
	ok "cat -u -- allows literal -u operand"
else
	not_ok "cat -u -- allows literal -u operand"
fi

want_text "$tmp/want" "stdin
"
make_file "$tmp/in" "stdin
"
check_stdin_stdout_file "cat -u with no operands reads stdin" 0 "$tmp/in" "$tmp/want" "$PISH_ROOT/bin/cat" -u

check_status_stderr "cat rejects unknown option" 2 "$PISH_ROOT/bin/cat" -n
check_status_stderr "cat rejects clustered no-op option" 2 "$PISH_ROOT/bin/cat" -uu

finish
