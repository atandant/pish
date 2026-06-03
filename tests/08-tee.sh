#!/bin/bash

PISH_TEST_NAME=tee
. "$PISH_TEST_LIB"

printf "tee data\n" | "$PISH_ROOT/bin/tee" "$tmp/a" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "tee data\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && cmp -s "$tmp/a" "$tmp/want" && cmp -s "$tmp/b" "$tmp/want"; then
	ok "tee writes stdout and files"
else
	not_ok "tee writes stdout and files"
fi

printf "more\n" | "$PISH_ROOT/bin/tee" -a "$tmp/a" >"$tmp/out" 2>"$tmp/err"
printf "tee data\nmore\n" >"$tmp/want"
if cmp -s "$tmp/a" "$tmp/want"; then ok "tee appends with -a"; else not_ok "tee appends with -a"; fi

printf "dash\n" | "$PISH_ROOT/bin/tee" -- "$tmp/-a" >"$tmp/out" 2>"$tmp/err"
printf "dash\n" >"$tmp/want"
if cmp -s "$tmp/-a" "$tmp/want"; then ok "tee -- allows option-looking filename"; else not_ok "tee -- allows option-looking filename"; fi

check_status_stderr "tee rejects unknown option" 2 "$PISH_ROOT/bin/tee" -x

mkdir "$tmp/dir"
printf "partial\n" | "$PISH_ROOT/bin/tee" "$tmp/dir" "$tmp/good" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "partial\n" >"$tmp/want"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && cmp -s "$tmp/good" "$tmp/want" && test -s "$tmp/err"; then
	ok "tee continues after file open failure"
else
	not_ok "tee continues after file open failure"
fi

if test ! -c /dev/full && test ! -e /dev/full; then
	ok "tee reports stdout failure (skipped: no /dev/full)"
else
	printf "fail\n" | "$PISH_ROOT/bin/tee" >/dev/full 2>"$tmp/err"
	got=$?
	if test "$got" -eq 1; then ok "tee reports stdout failure"; else not_ok "tee reports stdout failure"; fi
fi

finish
