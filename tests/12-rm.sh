#!/bin/bash

PISH_TEST_NAME=rm
. "$PISH_TEST_LIB"

printf "a\n" >"$tmp/a"
printf "b\n" >"$tmp/b"
"$PISH_ROOT/bin/rm" "$tmp/a" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/a" && test ! -e "$tmp/b"; then ok "rm removes multiple files"; else not_ok "rm removes multiple files"; fi

check_status_stderr "rm missing operand" 2 "$PISH_ROOT/bin/rm"
check_status_stderr "rm rejects unknown option" 2 "$PISH_ROOT/bin/rm" -r "$tmp/x"

check_status "rm -f ignores missing file" 0 "$PISH_ROOT/bin/rm" -f "$tmp/missing"
check_status "rm -f with no operands succeeds" 0 "$PISH_ROOT/bin/rm" -f

printf "keep\n" >"$tmp/keep"
"$PISH_ROOT/bin/rm" "$tmp/missing" "$tmp/keep" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test ! -e "$tmp/keep" && test -s "$tmp/err"; then ok "rm continues after missing file"; else not_ok "rm continues after missing file"; fi

printf "dash\n" >"$tmp/-f"
"$PISH_ROOT/bin/rm" -- "$tmp/-f" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test ! -e "$tmp/-f"; then ok "rm -- allows option-looking file"; else not_ok "rm -- allows option-looking file"; fi

mkdir "$tmp/dir"
"$PISH_ROOT/bin/rm" "$tmp/dir" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -d "$tmp/dir" && test -s "$tmp/err"; then ok "rm rejects directories"; else not_ok "rm rejects directories"; fi

(
	cd "$tmp" || exit 1
	"$PISH_ROOT/bin/rm" . >out 2>err
	got=$?
	if test "$got" -eq 1 && test -s err; then
		exit 0
	fi
	exit 1
)
if test "$?" -eq 0; then ok "rm refuses dot"; else not_ok "rm refuses dot"; fi

finish
