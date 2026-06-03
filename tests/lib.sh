set -u

fail=0
name=${PISH_TEST_NAME-test}
tmp=${TMPDIR-/tmp}/pish-$name-$$
run_status=0
run_stdout=$tmp/out
run_stderr=$tmp/err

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

print_file_note()
{
	label=$1
	file=$2

	if test -f "$file"; then
		size=`wc -c <"$file"`
		case $size in
		''|*[!0123456789]*)
			size=9999
			;;
		esac
		if test "$size" -le 2000; then
			echo "  $label ($file):"
			sed 's/^/    /' "$file"
		else
			echo "  $label: $file"
		fi
	else
		echo "  $label: $file (missing)"
	fi
}

report_capture_failure()
{
	desc=$1
	want=$2
	want_out=$3
	want_err=$4

	echo "not ok - $desc"
	echo "  status: got $run_status, wanted $want"
	print_file_note "stdout" "$run_stdout"
	print_file_note "stderr" "$run_stderr"
	case $want_out in
	'') ;;
	*) print_file_note "expected stdout" "$want_out" ;;
	esac
	case $want_err in
	'') ;;
	*) print_file_note "expected stderr" "$want_err" ;;
	esac
	fail=1
}

run_capture()
{
	run_stdout=$tmp/out
	run_stderr=$tmp/err
	"$@" >"$run_stdout" 2>"$run_stderr"
	run_status=$?
}

make_file()
{
	path=$1
	text=$2
	printf "%s" "$text" >"$path"
}

want_text()
{
	make_file "$@"
}

assert_cmp()
{
	desc=$1
	got=$2
	want=$3
	if cmp -s "$got" "$want"; then
		ok "$desc"
	else
		echo "not ok - $desc"
		print_file_note "got" "$got"
		print_file_note "want" "$want"
		fail=1
	fi
}

check_status()
{
	desc=$1
	want=$2
	shift 2
	run_capture "$@"
	if test "$run_status" -eq "$want"; then
		ok "$desc"
	else
		report_capture_failure "$desc" "$want" "" ""
	fi
}

check_status_stderr()
{
	desc=$1
	want=$2
	shift 2
	run_capture "$@"
	if test "$run_status" -eq "$want" && test ! -s "$run_stdout" && test -s "$run_stderr"; then
		ok "$desc"
	else
		report_capture_failure "$desc" "$want" "" ""
	fi
}

check_stdout()
{
	desc=$1
	want=$2
	shift 2
	run_capture "$@"
	printf "%s" "$want" >"$tmp/want"
	if test "$run_status" -eq 0 && cmp -s "$run_stdout" "$tmp/want"; then
		ok "$desc"
	else
		report_capture_failure "$desc" 0 "$tmp/want" ""
	fi
}

check_stdout_file()
{
	desc=$1
	want=$2
	want_out=$3
	shift 3
	run_capture "$@"
	if test "$run_status" -eq "$want" && cmp -s "$run_stdout" "$want_out" && test ! -s "$run_stderr"; then
		ok "$desc"
	else
		report_capture_failure "$desc" "$want" "$want_out" ""
	fi
}

check_stdout_file_stderr()
{
	desc=$1
	want=$2
	want_out=$3
	shift 3
	run_capture "$@"
	if test "$run_status" -eq "$want" && cmp -s "$run_stdout" "$want_out" && test -s "$run_stderr"; then
		ok "$desc"
	else
		report_capture_failure "$desc" "$want" "$want_out" ""
	fi
}

check_stdin_stdout_file()
{
	desc=$1
	want=$2
	in_file=$3
	want_out=$4
	shift 4
	run_stdout=$tmp/out
	run_stderr=$tmp/err
	"$@" >"$run_stdout" 2>"$run_stderr" <"$in_file"
	run_status=$?
	if test "$run_status" -eq "$want" && cmp -s "$run_stdout" "$want_out" && test ! -s "$run_stderr"; then
		ok "$desc"
	else
		report_capture_failure "$desc" "$want" "$want_out" ""
	fi
}

check_outputs()
{
	desc=$1
	want=$2
	want_out=$3
	want_err=$4
	shift 4
	run_capture "$@"
	if test "$run_status" -eq "$want" && cmp -s "$run_stdout" "$want_out" && cmp -s "$run_stderr" "$want_err"; then
		ok "$desc"
	else
		report_capture_failure "$desc" "$want" "$want_out" "$want_err"
	fi
}

check_empty_output()
{
	desc=$1
	want=$2
	shift 2
	run_capture "$@"
	if test "$run_status" -eq "$want" && test ! -s "$run_stdout" && test ! -s "$run_stderr"; then
		ok "$desc"
	else
		report_capture_failure "$desc" "$want" "" ""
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
