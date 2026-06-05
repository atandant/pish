#!/bin/sh

PISH_TEST_NAME=chmod-octal
. "$PISH_TEST_LIB"

mode_of()
{
	f=$1
	set -- $("$PISH_ROOT/bin/ls" -l "$f")
	printf '%s\n' "$1"
}

assert_mode()
{
	desc=$1
	file=$2
	want=$3
	got=$(mode_of "$file")
	if test "$got" = "$want"; then
		ok "$desc"
	else
		echo "not ok - $desc (got $got want $want)"
		fail=1
	fi
}

f=$tmp/f
: >"$f"

check_empty_output "chmod 644 succeeds" 0 "$PISH_ROOT/bin/chmod" 644 "$f"
assert_mode "chmod 644 sets rw-r--r--" "$f" "-rw-r--r--"

check_empty_output "chmod 0755 succeeds" 0 "$PISH_ROOT/bin/chmod" 0755 "$f"
assert_mode "chmod 0755 sets rwxr-xr-x" "$f" "-rwxr-xr-x"

check_empty_output "chmod 600 succeeds" 0 "$PISH_ROOT/bin/chmod" 600 "$f"
assert_mode "chmod 600 sets rw-------" "$f" "-rw-------"

check_empty_output "chmod 0 succeeds" 0 "$PISH_ROOT/bin/chmod" 0 "$f"
assert_mode "chmod 0 clears all bits" "$f" "----------"

finish
