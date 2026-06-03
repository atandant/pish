#!/bin/sh

PISH_TEST_NAME=ls-long
. "$PISH_TEST_LIB"

printf "xy" >"$tmp/longfile"
"$PISH_ROOT/bin/ls" -l "$tmp/longfile" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
case ${1-} in -?????????) long_mode_ok=1 ;; *) long_mode_ok=0 ;; esac
if test "$got" -eq 0 && test "$#" -eq 9 && test "$long_mode_ok" -eq 1 && test "${2-}" = 1 && test "${5-}" = 2 && test "${9-}" = "$tmp/longfile" && test ! -s "$tmp/err"; then ok "ls -l file prints long metadata"; else not_ok "ls -l file prints long metadata"; fi

mkdir "$tmp/longdir"
printf "xyz" >"$tmp/longdir/item"
"$PISH_ROOT/bin/ls" -l "$tmp/longdir" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
case ${1-} in -?????????) long_mode_ok=1 ;; *) long_mode_ok=0 ;; esac
if test "$got" -eq 0 && test "$#" -eq 9 && test "$long_mode_ok" -eq 1 && test "${2-}" = 1 && test "${5-}" = 3 && test "${9-}" = item && test ! -s "$tmp/err"; then ok "ls -l directory prints entry names"; else not_ok "ls -l directory prints entry names"; fi

mkdir "$tmp/base"
"$PISH_ROOT/bin/ls" -ld "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
case ${1-} in d?????????) long_mode_ok=1 ;; *) long_mode_ok=0 ;; esac
if test "$got" -eq 0 && test "$#" -eq 9 && test "$long_mode_ok" -eq 1 && test "${9-}" = "$tmp/base" && test ! -s "$tmp/err"; then ok "ls -ld long-prints directory operand"; else not_ok "ls -ld long-prints directory operand"; fi

finish
