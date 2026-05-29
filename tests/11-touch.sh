#!/bin/sh

PISH_TEST_NAME=touch
. "$PISH_TEST_LIB"

"$PISH_ROOT/bin/touch" "$tmp/a" "$tmp/b" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -f "$tmp/a" && test -f "$tmp/b"; then ok "touch creates multiple files"; else not_ok "touch creates multiple files"; fi

printf "keep\n" >"$tmp/a"
"$PISH_ROOT/bin/touch" "$tmp/a" >"$tmp/out" 2>"$tmp/err"
printf "keep\n" >"$tmp/want"
if cmp -s "$tmp/a" "$tmp/want"; then ok "touch preserves existing file contents"; else not_ok "touch preserves existing file contents"; fi

"$PISH_ROOT/bin/touch" -- "$tmp/-a" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && test -f "$tmp/-a"; then ok "touch -- allows option-looking file"; else not_ok "touch -- allows option-looking file"; fi

check_status_stderr "touch missing operand" 2 "$PISH_ROOT/bin/touch"
check_status_stderr "touch rejects unsupported option" 2 "$PISH_ROOT/bin/touch" -a "$tmp/opt"

"$PISH_ROOT/bin/touch" "$tmp/no/such/file" "$tmp/c" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 1 && test -f "$tmp/c" && test -s "$tmp/err"; then ok "touch continues after create failure"; else not_ok "touch continues after create failure"; fi

finish
