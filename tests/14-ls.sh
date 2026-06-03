#!/bin/sh

PISH_TEST_NAME=ls
. "$PISH_TEST_LIB"

mkdir "$tmp/base"
printf "z\n" >"$tmp/base/zeta"
printf "a\n" >"$tmp/base/alpha"
printf "dot\n" >"$tmp/base/.hidden"

(
	cd "$tmp/base" || exit 1
	"$PISH_ROOT/bin/ls" >"$tmp/out" 2>"$tmp/err"
)
got=$?
printf "alpha\nzeta\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls lists visible current-directory entries sorted"; else not_ok "ls lists visible current-directory entries sorted"; fi

"$PISH_ROOT/bin/ls" "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls directory lists that directory"; else not_ok "ls directory lists that directory"; fi

"$PISH_ROOT/bin/ls" "$tmp/base/zeta" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/base/zeta" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls file prints operand"; else not_ok "ls file prints operand"; fi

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

"$PISH_ROOT/bin/ls" -la "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
if test "$got" -eq 0 && test "$#" -eq 45 && test "${9-}" = . && test "${18-}" = .. && test "${27-}" = .hidden && test "${36-}" = alpha && test "${45-}" = zeta && test ! -s "$tmp/err"; then ok "ls -la includes dot entries in long output"; else not_ok "ls -la includes dot entries in long output"; fi

"$PISH_ROOT/bin/ls" -Al "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
if test "$got" -eq 0 && test "$#" -eq 27 && test "${9-}" = .hidden && test "${18-}" = alpha && test "${27-}" = zeta && test ! -s "$tmp/err"; then ok "ls -Al includes hidden entries but skips dot entries"; else not_ok "ls -Al includes hidden entries but skips dot entries"; fi

"$PISH_ROOT/bin/ls" -d "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/base" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -d prints directory operand"; else not_ok "ls -d prints directory operand"; fi

(
	cd "$tmp/base" || exit 1
	"$PISH_ROOT/bin/ls" -d >"$tmp/out" 2>"$tmp/err"
)
got=$?
printf ".\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -d with no operands prints dot"; else not_ok "ls -d with no operands prints dot"; fi

"$PISH_ROOT/bin/ls" -ad "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/base" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -ad does not read directory entries"; else not_ok "ls -ad does not read directory entries"; fi

"$PISH_ROOT/bin/ls" -ld "$tmp/base" >"$tmp/out" 2>"$tmp/err"
got=$?
set -- `cat "$tmp/out"`
case ${1-} in d?????????) long_mode_ok=1 ;; *) long_mode_ok=0 ;; esac
if test "$got" -eq 0 && test "$#" -eq 9 && test "$long_mode_ok" -eq 1 && test "${9-}" = "$tmp/base" && test ! -s "$tmp/err"; then ok "ls -ld long-prints directory operand"; else not_ok "ls -ld long-prints directory operand"; fi

mkdir "$tmp/linkdir"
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

mkdir "$tmp/-dashdir"
printf "x\n" >"$tmp/-dashdir/x"
"$PISH_ROOT/bin/ls" -- "$tmp/-dashdir" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "x\n" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -- allows option-looking directory"; else not_ok "ls -- allows option-looking directory"; fi

check_status_stderr "ls rejects unknown option" 2 "$PISH_ROOT/bin/ls" -R

printf "ok\n" >"$tmp/good"
"$PISH_ROOT/bin/ls" "$tmp/missing" "$tmp/good" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/good" >"$tmp/want"
if test "$got" -eq 1 && cmp -s "$tmp/out" "$tmp/want" && test -s "$tmp/err"; then ok "ls missing operand reports and continues"; else not_ok "ls missing operand reports and continues"; fi

mkdir "$tmp/d1" "$tmp/d2"
printf "b\n" >"$tmp/d1/b"
printf "a\n" >"$tmp/d2/a"
"$PISH_ROOT/bin/ls" "$tmp/d2" "$tmp/d1" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s:\nb\n\n%s:\na\n" "$tmp/d1" "$tmp/d2" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls multiple directories use sorted headers and blank separation"; else not_ok "ls multiple directories use sorted headers and blank separation"; fi

"$PISH_ROOT/bin/ls" "$tmp/good" "$tmp/d1" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n\n%s:\nb\n" "$tmp/good" "$tmp/d1" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls file operands print before directory contents"; else not_ok "ls file operands print before directory contents"; fi

"$PISH_ROOT/bin/ls" -d "$tmp/d1" "$tmp/good" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n%s\n" "$tmp/d1" "$tmp/good" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then ok "ls -d sorts directories with file operands without headers"; else not_ok "ls -d sorts directories with file operands without headers"; fi

check_dev_full "ls reports stdout failure" 1 "$PISH_ROOT/bin/ls" "$tmp/good"

finish
