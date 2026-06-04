#!/bin/sh

PISH_TEST_NAME=ls-hidden
. "$PISH_TEST_LIB"

mkdir "$tmp/base"
printf "z\n" >"$tmp/base/zeta"
printf "a\n" >"$tmp/base/alpha"
printf "dot\n" >"$tmp/base/.hidden"

"$PISH_ROOT/bin/ls" -a "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
printf ".\n..\n.hidden\nalpha\nzeta\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -a includes dot entries sorted"; else not_ok "ls -a includes dot entries sorted"; fi

"$PISH_ROOT/bin/ls" -A "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
printf ".hidden\nalpha\nzeta\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -A includes hidden entries but skips dot entries"; else not_ok "ls -A includes hidden entries but skips dot entries"; fi

"$PISH_ROOT/bin/ls" -Aa "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
printf ".\n..\n.hidden\nalpha\nzeta\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -Aa includes all dot entries"; else not_ok "ls -Aa includes all dot entries"; fi

"$PISH_ROOT/bin/ls" -1a "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -1 combines with -a as a no-op"; else not_ok "ls -1 combines with -a as a no-op"; fi

"$PISH_ROOT/bin/ls" -la "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
if test "$got" -eq 0 && test "$#" -eq 45 && test "${9-}" = . && test "${18-}" = .. && test "${27-}" = .hidden && test "${36-}" = alpha && test "${45-}" = zeta && test ! -s "$tmp/err"; then ok "ls -la includes dot entries in long output"; else not_ok "ls -la includes dot entries in long output"; fi

"$PISH_ROOT/bin/ls" -Al "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
if test "$got" -eq 0 && test "$#" -eq 27 && test "${9-}" = .hidden && test "${18-}" = alpha && test "${27-}" = zeta && test ! -s "$tmp/err"; then ok "ls -Al includes hidden entries but skips dot entries"; else not_ok "ls -Al includes hidden entries but skips dot entries"; fi

finish
