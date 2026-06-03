#!/bin/bash

set -u

fail=0
root=${PISH_ROOT-`pwd`}

for t in "$root"/tests/*.sh; do
	case "$t" in
	*/run.sh|*/lib.sh|*/bwrap-test.sh)
		continue
		;;
	esac
	PISH_ROOT=$root PISH_TEST_LIB=$root/tests/lib.sh sh "$t" || fail=1
done

for t in "$root"/tests/bin/*; do
	test -f "$t" || continue
	test -x "$t" || continue
	PISH_ROOT=$root TZ=UTC0 "$t" || fail=1
done

exit "$fail"
