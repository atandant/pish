#!/bin/sh

PISH_TEST_NAME=ls-symlinks
. "$PISH_TEST_LIB"

mkdir "$tmp/base" "$tmp/linkdir"
printf "z\n" >"$tmp/base/zeta"
printf "via\n" >"$tmp/linkdir/item"
ln -s "$tmp/linkdir" "$tmp/link-to-dir"
ln -s "$tmp/base/zeta" "$tmp/link-to-file"
ln -s "$tmp/missing-target" "$tmp/broken-link"

"$PISH_ROOT/bin/ls" "$tmp/link-to-dir" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "item\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls symlink to directory lists target contents"; else not_ok "ls symlink to directory lists target contents"; fi

"$PISH_ROOT/bin/ls" -l "$tmp/link-to-file" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
case ${1-} in l?????????) long_mode_ok=1 ;; *) long_mode_ok=0 ;; esac
if test "$got" -eq 0 && test "$#" -eq 11 && test "$long_mode_ok" -eq 1 && test "${9-}" = "$tmp/link-to-file" && test "${10-}" = "->" && test "${11-}" = "$tmp/base/zeta" && test ! -s "$tmp/err"; then ok "ls -l symlink to file prints symlink target"; else not_ok "ls -l symlink to file prints symlink target"; fi

"$PISH_ROOT/bin/ls" -l "$tmp/link-to-dir" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
case ${1-} in l?????????) long_mode_ok=1 ;; *) long_mode_ok=0 ;; esac
if test "$got" -eq 0 && test "$#" -eq 11 && test "$long_mode_ok" -eq 1 && test "${9-}" = "$tmp/link-to-dir" && test "${10-}" = "->" && test "${11-}" = "$tmp/linkdir" && test ! -s "$tmp/err"; then ok "ls -l symlink to directory prints symlink target"; else not_ok "ls -l symlink to directory prints symlink target"; fi

"$PISH_ROOT/bin/ls" -ld "$tmp/link-to-dir" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
case ${1-} in l?????????) long_mode_ok=1 ;; *) long_mode_ok=0 ;; esac
if test "$got" -eq 0 && test "$#" -eq 11 && test "$long_mode_ok" -eq 1 && test "${9-}" = "$tmp/link-to-dir" && test "${10-}" = "->" && test "${11-}" = "$tmp/linkdir" && test ! -s "$tmp/err"; then ok "ls -ld symlink to directory prints symlink target"; else not_ok "ls -ld symlink to directory prints symlink target"; fi

"$PISH_ROOT/bin/ls" -l "$tmp/broken-link" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
case ${1-} in l?????????) long_mode_ok=1 ;; *) long_mode_ok=0 ;; esac
if test "$got" -eq 0 && test "$#" -eq 11 && test "$long_mode_ok" -eq 1 && test "${9-}" = "$tmp/broken-link" && test "${10-}" = "->" && test "${11-}" = "$tmp/missing-target" && test ! -s "$tmp/err"; then ok "ls -l broken symlink prints symlink target"; else not_ok "ls -l broken symlink prints symlink target"; fi

"$PISH_ROOT/bin/ls" "$tmp/broken-link" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/broken-link" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls broken symlink prints operand"; else not_ok "ls broken symlink prints operand"; fi

finish
