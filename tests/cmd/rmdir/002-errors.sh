#!/bin/sh

PISH_TEST_NAME=rmdir-errors
. "$PISH_TEST_LIB"

mkdir "$tmp/nonempty" "$tmp/keep" "$tmp/remove"
make_file "$tmp/nonempty/file" "x"
make_file "$tmp/plain" "x"

check_status_stderr "rmdir missing operand" 2 "$PISH_ROOT/bin/rmdir"
check_status_stderr "rmdir rejects unknown option" 2 "$PISH_ROOT/bin/rmdir" -x "$tmp/keep"

"$PISH_ROOT/bin/rmdir" "$tmp/nonempty" "$tmp/remove" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/nonempty" && test ! -e "$tmp/remove" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "rmdir continues after non-empty directory"
else
	not_ok "rmdir continues after non-empty directory"
fi

"$PISH_ROOT/bin/rmdir" "$tmp/plain" "$tmp/keep" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -f "$tmp/plain" && test ! -e "$tmp/keep" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "rmdir continues after non-directory operand"
else
	not_ok "rmdir continues after non-directory operand"
fi

check_status_stderr "rmdir reports missing directory" 1 \
	"$PISH_ROOT/bin/rmdir" "$tmp/missing"

mkdir -p "$tmp/parent/child"
make_file "$tmp/parent/sibling" "x"
"$PISH_ROOT/bin/rmdir" -p "$tmp/parent/child" "$tmp/remove" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/parent" && test ! -e "$tmp/parent/child" && test ! -e "$tmp/remove" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "rmdir -p reports parent failure and continues"
else
	not_ok "rmdir -p reports parent failure and continues"
fi

finish
