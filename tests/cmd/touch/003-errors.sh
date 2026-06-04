#!/bin/sh

PISH_TEST_NAME=touch-errors
. "$PISH_TEST_LIB"

check_status_stderr "touch missing operand" 2 "$PISH_ROOT/bin/touch"
check_status_stderr "touch rejects unsupported option" 2 "$PISH_ROOT/bin/touch" -a "$tmp/opt"
check_status_stderr "touch rejects another unsupported option" 2 "$PISH_ROOT/bin/touch" -m "$tmp/opt"

"$PISH_ROOT/bin/touch" "$tmp/no/such/file" "$tmp/c" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -f "$tmp/c" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "touch continues after create failure"
else
	not_ok "touch continues after create failure"
fi

mkdir "$tmp/notparent"
make_file "$tmp/notparent/file" "x"
"$PISH_ROOT/bin/touch" "$tmp/notparent/file/child" "$tmp/after" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -f "$tmp/after" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "touch continues after non-directory parent"
else
	not_ok "touch continues after non-directory parent"
fi

make_file "$tmp/after-c" "after
"
"$PISH_ROOT/bin/touch" -c "$tmp/notparent/file/child" "$tmp/after-c" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -f "$tmp/after-c" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "touch -c still reports non-directory parent"
else
	not_ok "touch -c still reports non-directory parent"
fi

finish
