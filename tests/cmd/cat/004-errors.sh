#!/bin/sh

PISH_TEST_NAME=cat-errors
. "$PISH_TEST_LIB"

make_file "$tmp/a" "abc
"
want_text "$tmp/want" "abc
"
check_stdout_file_stderr "cat continues after missing input" 1 "$tmp/want" "$PISH_ROOT/bin/cat" "$tmp/missing" "$tmp/a"

"$PISH_ROOT/bin/cat" "$tmp/missing1" "$tmp/missing2" "$tmp/a" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then
	ok "cat preserves exit 1 after multiple missing inputs"
else
	not_ok "cat preserves exit 1 after multiple missing inputs"
fi

mkdir "$tmp/dir"
"$PISH_ROOT/bin/cat" "$tmp/dir" "$tmp/a" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then
	ok "cat reports directory operand and continues"
else
	not_ok "cat reports directory operand and continues"
fi

check_dev_full "cat reports stdout failure" 1 "$PISH_ROOT/bin/cat" "$tmp/a"

finish
