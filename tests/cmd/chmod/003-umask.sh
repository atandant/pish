#!/bin/sh

PISH_TEST_NAME=chmod-umask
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

umask 022
"$PISH_ROOT/bin/chmod" 000 "$f"
check_empty_output "chmod +w under umask 022" 0 "$PISH_ROOT/bin/chmod" +w "$f"
assert_mode "bare +w masked to owner only" "$f" "--w-------"

"$PISH_ROOT/bin/chmod" 000 "$f"
check_empty_output "chmod a+w ignores umask" 0 "$PISH_ROOT/bin/chmod" a+w "$f"
assert_mode "explicit a+w unmasked" "$f" "--w--w--w-"

"$PISH_ROOT/bin/chmod" 644 "$f"
check_empty_output "chmod +x under umask 022" 0 "$PISH_ROOT/bin/chmod" +x "$f"
assert_mode "bare +x adds all execute (none masked)" "$f" "-rwxr-xr-x"

umask 027
"$PISH_ROOT/bin/chmod" 000 "$f"
check_empty_output "chmod =rwx under umask 027" 0 "$PISH_ROOT/bin/chmod" =rwx "$f"
assert_mode "bare =rwx masked by umask 027" "$f" "-rwxr-x---"

finish
