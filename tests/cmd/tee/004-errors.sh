#!/bin/sh

PISH_TEST_NAME=tee-errors
. "$PISH_TEST_LIB"

check_status_stderr "tee rejects unknown option" 2 "$PISH_ROOT/bin/tee" -x

mkdir "$tmp/dir"
make_file "$tmp/in" "partial
"
want_text "$tmp/want" "partial
"
"$PISH_ROOT/bin/tee" "$tmp/dir" "$tmp/good" >"$tmp/out" 2>"$tmp/err" <"$tmp/in"
got=$?
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then
	ok "tee continues after file open failure"
else
	not_ok "tee continues after file open failure"
fi
assert_cmp "tee still writes later good output after open failure" "$tmp/good" "$tmp/want"
if test -s "$tmp/err"; then ok "tee open failure reports stderr"; else not_ok "tee open failure reports stderr"; fi

if test ! -c /dev/full && test ! -e /dev/full; then
	ok "tee reports stdout failure (skipped: no /dev/full)"
	ok "tee reports file write failure (skipped: no /dev/full)"
else
	make_file "$tmp/failin" "fail
"
	"$PISH_ROOT/bin/tee" >/dev/full 2>"$tmp/err" <"$tmp/failin"
	got=$?
	if test "$got" -eq 1 && test -s "$tmp/err"; then
		ok "tee reports stdout failure"
	else
		not_ok "tee reports stdout failure"
	fi

	"$PISH_ROOT/bin/tee" /dev/full "$tmp/good2" >"$tmp/out" 2>"$tmp/err" <"$tmp/failin"
	got=$?
	if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/failin" && cmp -s "$tmp/good2" "$tmp/failin" && test -s "$tmp/err"; then
		ok "tee reports file write failure"
	else
		not_ok "tee reports file write failure"
	fi
fi

finish
