#!/bin/sh

PISH_TEST_NAME=rm-directories
. "$PISH_TEST_LIB"

mkdir "$tmp/dir" "$tmp/nonempty"
make_file "$tmp/nonempty/file" "x"

"$PISH_ROOT/bin/rm" "$tmp/dir" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/dir" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "rm rejects empty directory"
else
	not_ok "rm rejects empty directory"
fi

"$PISH_ROOT/bin/rm" "$tmp/nonempty" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/nonempty" && test -f "$tmp/nonempty/file" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "rm rejects non-empty directory"
else
	not_ok "rm rejects non-empty directory"
fi

"$PISH_ROOT/bin/rm" -f "$tmp/dir" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/dir" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "rm -f still rejects directories"
else
	not_ok "rm -f still rejects directories"
fi

finish
