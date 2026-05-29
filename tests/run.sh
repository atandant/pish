#!/bin/sh

set -u

fail=0
root=${PISH_ROOT-`pwd`}

for t in "$root"/tests/*.sh; do
	case "$t" in
	*/run.sh|*/lib.sh)
		continue
		;;
	esac
	PISH_ROOT=$root PISH_TEST_LIB=$root/tests/lib.sh sh "$t" || fail=1
done

exit "$fail"
