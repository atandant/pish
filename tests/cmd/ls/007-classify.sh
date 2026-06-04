#!/bin/sh

PISH_TEST_NAME=ls-classify
. "$PISH_TEST_LIB"

mkdir "$tmp/base" "$tmp/base/dir"
printf "x\n" >"$tmp/base/reg"
chmod +x "$tmp/base/reg"
ln -s reg "$tmp/base/link"
mkfifo "$tmp/base/pipe" 2>/dev/null || true

"$PISH_ROOT/bin/ls" -dF "$tmp/base/dir" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s/\n" "$tmp/base/dir" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then
	ok "ls -dF directory operand"
else
	not_ok "ls -dF directory operand"
fi

"$PISH_ROOT/bin/ls" -F "$tmp/base/reg" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s*\n" "$tmp/base/reg" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then
	ok "ls -F executable regular file"
else
	not_ok "ls -F executable regular file"
fi

printf "y\n" >"$tmp/base/plain"
"$PISH_ROOT/bin/ls" -F "$tmp/base/plain" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s\n" "$tmp/base/plain" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then
	ok "ls -F non-executable regular file"
else
	not_ok "ls -F non-executable regular file"
fi

"$PISH_ROOT/bin/ls" -F "$tmp/base/link" >"$tmp/out" 2>"$tmp/err"
got=$?
printf "%s@\n" "$tmp/base/link" >"$tmp/want"
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then
	ok "ls -F symlink operand"
else
	not_ok "ls -F symlink operand"
fi

if test -p "$tmp/base/pipe"; then
	"$PISH_ROOT/bin/ls" -F "$tmp/base/pipe" >"$tmp/out" 2>"$tmp/err"
	got=$?
	printf "%s|\n" "$tmp/base/pipe" >"$tmp/want"
	if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then
		ok "ls -F fifo operand"
	else
		not_ok "ls -F fifo operand"
	fi
fi

(
	cd "$tmp/base" || exit 1
	"$PISH_ROOT/bin/ls" -F >"$tmp/out" 2>"$tmp/err"
)
got=$?
printf "dir/\nlink@\npipe|\nplain\nreg*\n" >"$tmp/want"
if test -p "$tmp/base/pipe"; then
	:
else
	printf "dir/\nlink@\nplain\nreg*\n" >"$tmp/want"
fi
if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want" && test ! -s "$tmp/err"; then
	ok "ls -F directory listing"
else
	not_ok "ls -F directory listing"
fi

"$PISH_ROOT/bin/ls" -lF "$tmp/base/reg" >"$tmp/out" 2>"$tmp/err"
got=$?
if test "$got" -eq 0 && grep -q 'reg\*$' "$tmp/out" && test ! -s "$tmp/err"; then
	ok "ls -lF appends indicator after name"
else
	not_ok "ls -lF appends indicator after name"
fi

"$PISH_ROOT/bin/ls" -Fz 2>"$tmp/err" >/dev/null
got=$?
if test "$got" -eq 2 && grep -q 'unknown option' "$tmp/err"; then
	ok "ls -F rejects unknown option"
else
	not_ok "ls -F rejects unknown option"
fi

finish
