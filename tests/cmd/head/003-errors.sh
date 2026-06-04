#!/bin/sh

PISH_TEST_NAME=head-errors
. "$PISH_TEST_LIB"

make_file "$tmp/a" "1
2
"
make_file "$tmp/b" "x
y
"

check_status_stderr "head rejects nonnumeric count" 2 "$PISH_ROOT/bin/head" -n x "$tmp/a"
check_status_stderr "head rejects negative count" 2 "$PISH_ROOT/bin/head" -n -1 "$tmp/a"
check_status_stderr "head rejects signed positive count" 2 "$PISH_ROOT/bin/head" -n +1 "$tmp/a"
check_status_stderr "head rejects whitespace count" 2 "$PISH_ROOT/bin/head" -n " 1" "$tmp/a"
check_status_stderr "head rejects old-style count" 2 "$PISH_ROOT/bin/head" -1 "$tmp/a"
check_status_stderr "head rejects missing -n argument" 2 "$PISH_ROOT/bin/head" -n
check_status_stderr "head rejects nonnumeric byte count" 2 "$PISH_ROOT/bin/head" -c x "$tmp/a"
check_status_stderr "head rejects negative byte count" 2 "$PISH_ROOT/bin/head" -c -1 "$tmp/a"
check_status_stderr "head rejects signed positive byte count" 2 "$PISH_ROOT/bin/head" -c +1 "$tmp/a"
check_status_stderr "head rejects whitespace byte count" 2 "$PISH_ROOT/bin/head" -c " 1" "$tmp/a"
check_status_stderr "head rejects missing -c argument" 2 "$PISH_ROOT/bin/head" -c

"$PISH_ROOT/bin/head" -n1 "$tmp/missing" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
want_text "$tmp/want" "x
"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then
	ok "head continues after missing input"
else
	not_ok "head continues after missing input"
fi

"$PISH_ROOT/bin/head" -c2 "$tmp/missing" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
want_text "$tmp/want" "x
"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then
	ok "head -c continues after missing input"
else
	not_ok "head -c continues after missing input"
fi

check_dev_full "head reports stdout failure" 1 "$PISH_ROOT/bin/head" -n1 "$tmp/a"
check_dev_full "head -c reports stdout failure" 1 "$PISH_ROOT/bin/head" -c1 "$tmp/a"

finish
