#!/bin/sh

PISH_TEST_NAME=rmdir-basic
. "$PISH_TEST_LIB"

mkdir "$tmp/one" "$tmp/a" "$tmp/b" "$tmp/-x"

check_empty_output "rmdir removes one directory" 0 \
	"$PISH_ROOT/bin/rmdir" "$tmp/one"
if test ! -e "$tmp/one"; then ok "single directory is gone"; else not_ok "single directory is gone"; fi

check_empty_output "rmdir removes multiple directories" 0 \
	"$PISH_ROOT/bin/rmdir" "$tmp/a" "$tmp/b"
if test ! -e "$tmp/a" && test ! -e "$tmp/b"; then
	ok "multiple directories are gone"
else
	not_ok "multiple directories are gone"
fi

check_empty_output "rmdir -- allows option-looking directory" 0 \
	"$PISH_ROOT/bin/rmdir" -- "$tmp/-x"
if test ! -e "$tmp/-x"; then ok "option-looking directory is gone"; else not_ok "option-looking directory is gone"; fi

mkdir -p "$tmp/p/a/b"
(
	cd "$tmp" || exit 1
	"$PISH_ROOT/bin/rmdir" -p p/a/b
) >"$tmp/out" 2>"$tmp/err"
run_status=$?
if test "$run_status" -eq 0 && test ! -s "$tmp/out" && test ! -s "$tmp/err"; then
	ok "rmdir -p removes empty parents"
else
	report_capture_failure "rmdir -p removes empty parents" 0 "" ""
fi
if test ! -e "$tmp/p"; then ok "rmdir -p removed parent chain"; else not_ok "rmdir -p removed parent chain"; fi

mkdir -p "$tmp/slash/a/b"
(
	cd "$tmp" || exit 1
	"$PISH_ROOT/bin/rmdir" -p slash/a/b/
) >"$tmp/out" 2>"$tmp/err"
run_status=$?
if test "$run_status" -eq 0 && test ! -s "$tmp/out" && test ! -s "$tmp/err"; then
	ok "rmdir -p accepts trailing slash"
else
	report_capture_failure "rmdir -p accepts trailing slash" 0 "" ""
fi
if test ! -e "$tmp/slash"; then ok "rmdir -p trailing slash removed parent chain"; else not_ok "rmdir -p trailing slash removed parent chain"; fi

mkdir -p "$tmp/double/a/b"
(
	cd "$tmp" || exit 1
	"$PISH_ROOT/bin/rmdir" -p double//a//b
) >"$tmp/out" 2>"$tmp/err"
run_status=$?
if test "$run_status" -eq 0 && test ! -s "$tmp/out" && test ! -s "$tmp/err"; then
	ok "rmdir -p accepts repeated slashes"
else
	report_capture_failure "rmdir -p accepts repeated slashes" 0 "" ""
fi
if test ! -e "$tmp/double"; then ok "rmdir -p repeated slashes removed parent chain"; else not_ok "rmdir -p repeated slashes removed parent chain"; fi

mkdir -p "$tmp/-p/a"
(
	cd "$tmp" || exit 1
	"$PISH_ROOT/bin/rmdir" -p -- -p/a
) >"$tmp/out" 2>"$tmp/err"
run_status=$?
if test "$run_status" -eq 0 && test ! -s "$tmp/out" && test ! -s "$tmp/err"; then
	ok "rmdir -p -- allows option-looking directory"
else
	report_capture_failure "rmdir -p -- allows option-looking directory" 0 "" ""
fi
if test ! -e "$tmp/-p"; then ok "rmdir -p -- removed option-looking parent chain"; else not_ok "rmdir -p -- removed option-looking parent chain"; fi

mkdir -p "$tmp/multi-a/a" "$tmp/multi-b/b"
(
	cd "$tmp" || exit 1
	"$PISH_ROOT/bin/rmdir" -p multi-a/a multi-b/b
) >"$tmp/out" 2>"$tmp/err"
run_status=$?
if test "$run_status" -eq 0 && test ! -s "$tmp/out" && test ! -s "$tmp/err"; then
	ok "rmdir -p processes multiple operands"
else
	report_capture_failure "rmdir -p processes multiple operands" 0 "" ""
fi
if test ! -e "$tmp/multi-a" && test ! -e "$tmp/multi-b"; then ok "rmdir -p multiple operands removed parents"; else not_ok "rmdir -p multiple operands removed parents"; fi

finish
