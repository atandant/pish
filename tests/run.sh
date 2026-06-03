#!/bin/sh

set -u

fail=0
root=${PISH_ROOT-`pwd`}
nested_tests=${TMPDIR-/tmp}/pish-run-tests-$$

trap 'rm -f "$nested_tests"' 0 1 2 3 15

run_shell_test()
{
	t=$1
	PISH_ROOT=$root PISH_TEST_LIB=$root/tests/lib.sh sh "$t" || fail=1
}

for t in "$root"/tests/*.sh; do
	case "$t" in
	*/run.sh|*/lib.sh|*/bwrap-test.sh)
		continue
		;;
	esac
	run_shell_test "$t"
done

if test -d "$root/tests/cmd"; then
	find "$root/tests/cmd" -type f -name '*.sh' | sort >"$nested_tests" || fail=1
	while IFS= read -r t; do
		run_shell_test "$t"
	done <"$nested_tests"
fi

for t in "$root"/tests/bin/*; do
	test -f "$t" || continue
	test -x "$t" || continue
	PISH_ROOT=$root TZ=UTC0 "$t" || fail=1
done

exit "$fail"
