#!/bin/sh

PISH_TEST_NAME=mkdir-errors
. "$PISH_TEST_LIB"

check_status_stderr "mkdir missing operand" 2 "$PISH_ROOT/bin/mkdir"
check_status_stderr "mkdir rejects unknown option" 2 "$PISH_ROOT/bin/mkdir" -x "$tmp/p"
check_status_stderr "mkdir rejects invalid mode digit" 2 "$PISH_ROOT/bin/mkdir" -m 778 "$tmp/bad"
check_status_stderr "mkdir rejects empty mode" 2 "$PISH_ROOT/bin/mkdir" -m "" "$tmp/bad"
check_status_stderr "mkdir rejects missing mode argument" 2 "$PISH_ROOT/bin/mkdir" -m
check_status_stderr "mkdir rejects oversized leading-zero mode" 2 \
	"$PISH_ROOT/bin/mkdir" -m 077777 "$tmp/bad2"

mkdir "$tmp/existing"
"$PISH_ROOT/bin/mkdir" "$tmp/existing" "$tmp/created" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/created" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "mkdir continues after existing directory"
else
	not_ok "mkdir continues after existing directory"
fi

mkdir "$tmp/notparent"
make_file "$tmp/notparent/file" "x"
"$PISH_ROOT/bin/mkdir" "$tmp/notparent/file/child" "$tmp/after" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/after" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "mkdir continues after non-directory parent"
else
	not_ok "mkdir continues after non-directory parent"
fi

"$PISH_ROOT/bin/mkdir" -p "$tmp/notparent/file/child" "$tmp/after-p" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/after-p" && test -s "$tmp/err" && test ! -s "$tmp/out"; then
	ok "mkdir -p continues after non-directory parent"
else
	not_ok "mkdir -p continues after non-directory parent"
fi

make_file "$tmp/plain-existing" "x"
check_status_stderr "mkdir -p rejects existing non-directory final operand" 1 \
	"$PISH_ROOT/bin/mkdir" -p "$tmp/plain-existing"

finish
