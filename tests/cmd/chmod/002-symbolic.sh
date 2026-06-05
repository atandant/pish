#!/bin/sh

PISH_TEST_NAME=chmod-symbolic
. "$PISH_TEST_LIB"

# umask 000 makes bare-who clauses fully deterministic in this file; the
# umask interaction itself is exercised in 003-umask.sh.
umask 000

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

"$PISH_ROOT/bin/chmod" 644 "$f"
check_empty_output "chmod u+x succeeds" 0 "$PISH_ROOT/bin/chmod" u+x "$f"
assert_mode "u+x adds owner execute" "$f" "-rwxr--r--"

"$PISH_ROOT/bin/chmod" 666 "$f"
check_empty_output "chmod go-w succeeds" 0 "$PISH_ROOT/bin/chmod" go-w "$f"
assert_mode "go-w clears group/other write" "$f" "-rw-r--r--"

"$PISH_ROOT/bin/chmod" 751 "$f"
check_empty_output "chmod a=r succeeds" 0 "$PISH_ROOT/bin/chmod" a=r "$f"
assert_mode "a=r sets read only everywhere" "$f" "-r--r--r--"

"$PISH_ROOT/bin/chmod" 044 "$f"
check_empty_output "chmod u+rw,g-r succeeds" 0 "$PISH_ROOT/bin/chmod" u+rw,g-r "$f"
assert_mode "comma clauses apply in order" "$f" "-rw----r--"

"$PISH_ROOT/bin/chmod" 666 "$f"
check_empty_output "chmod u+x-w succeeds" 0 "$PISH_ROOT/bin/chmod" u+x-w "$f"
assert_mode "multiple ops in one clause" "$f" "-r-xrw-rw-"

"$PISH_ROOT/bin/chmod" 666 "$f"
check_empty_output "chmod -w (leading-dash mode) succeeds" 0 "$PISH_ROOT/bin/chmod" -w "$f"
assert_mode "leading-dash -w removes write" "$f" "-r--r--r--"

"$PISH_ROOT/bin/chmod" 666 "$f"
check_empty_output "chmod -- -w succeeds" 0 "$PISH_ROOT/bin/chmod" -- -w "$f"
assert_mode "-- then -w removes write" "$f" "-r--r--r--"

finish
