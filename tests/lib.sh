set -u

fail=0
name=${PISH_TEST_NAME-test}
tmp=${TMPDIR-/tmp}/pish-$name-$$

mkdir "$tmp" || exit 1
trap 'rm -rf "$tmp"' 0 1 2 3 15

ok()
{
	echo "ok - $1"
}

not_ok()
{
	echo "not ok - $1"
	fail=1
}

finish()
{
	exit "$fail"
}

check_status()
{
	desc=$1
	want=$2
	shift 2
	"$@" >"$tmp/out" 2>"$tmp/err"
	got=$?
	if test "$got" -eq "$want"; then
		ok "$desc"
	else
		echo "not ok - $desc: status $got, wanted $want"
		fail=1
	fi
}

check_status_stderr()
{
	desc=$1
	want=$2
	shift 2
	"$@" >"$tmp/out" 2>"$tmp/err"
	got=$?
	if test "$got" -eq "$want" && test -s "$tmp/err"; then
		ok "$desc"
	else
		echo "not ok - $desc: status $got, wanted $want, stderr must be non-empty"
		fail=1
	fi
}

check_stdout()
{
	desc=$1
	want=$2
	shift 2
	"$@" >"$tmp/out" 2>"$tmp/err"
	got=$?
	printf "%s" "$want" >"$tmp/want"
	if test "$got" -eq 0 && cmp -s "$tmp/out" "$tmp/want"; then
		ok "$desc"
	else
		echo "not ok - $desc"
		fail=1
	fi
}

check_empty_output()
{
	desc=$1
	want=$2
	shift 2
	"$@" >"$tmp/out" 2>"$tmp/err"
	got=$?
	if test "$got" -eq "$want" && test ! -s "$tmp/out" && test ! -s "$tmp/err"; then
		ok "$desc"
	else
		echo "not ok - $desc"
		fail=1
	fi
}

check_dev_full()
{
	desc=$1
	want=$2
	shift 2
	if test ! -c /dev/full && test ! -e /dev/full; then
		echo "ok - $desc (skipped: no /dev/full)"
		return
	fi
	"$@" >/dev/full 2>"$tmp/err"
	got=$?
	if test "$got" -eq "$want"; then
		ok "$desc"
	else
		echo "not ok - $desc: status $got, wanted $want"
		fail=1
	fi
}
