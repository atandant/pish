#!/bin/sh

PISH_TEST_NAME=chmod-errors
. "$PISH_TEST_LIB"

f=$tmp/f
: >"$f"

check_status_stderr "invalid symbolic mode is usage error" 2 \
	"$PISH_ROOT/bin/chmod" u+q "$f"

check_status_stderr "bad octal digit is usage error" 2 \
	"$PISH_ROOT/bin/chmod" 678 "$f"

check_status_stderr "no operands is usage error" 2 \
	"$PISH_ROOT/bin/chmod"

check_status_stderr "mode without file is usage error" 2 \
	"$PISH_ROOT/bin/chmod" 644

check_status_stderr "nonexistent file is runtime failure" 1 \
	"$PISH_ROOT/bin/chmod" 644 "$tmp/missing"

# partial failure: good operand applied, bad operand reported, exit 1
"$PISH_ROOT/bin/chmod" 600 "$f"
check_status "partial failure exits 1" 1 \
	"$PISH_ROOT/bin/chmod" 644 "$f" "$tmp/missing"
set -- $("$PISH_ROOT/bin/ls" -l "$f")
if test "$1" = "-rw-r--r--"; then
	ok "good operand still changed on partial failure"
else
	echo "not ok - good operand still changed on partial failure (got $1)"
	fail=1
fi

check_empty_output "chmod -- ends options" 0 \
	"$PISH_ROOT/bin/chmod" -- 644 "$f"

finish
