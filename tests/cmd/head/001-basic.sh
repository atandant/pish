#!/bin/sh

PISH_TEST_NAME=head-basic
. "$PISH_TEST_LIB"

make_file "$tmp/a" "1
2
3
4
5
6
7
8
9
10
11
"
make_file "$tmp/b" "x
y
"

want_text "$tmp/want" "1
2
3
4
5
6
7
8
9
10
"
check_stdout_file "head default ten lines" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" "$tmp/a"

want_text "$tmp/want" "1
2
"
check_stdout_file "head -n separate" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -n 2 "$tmp/a"

want_text "$tmp/want" "1
"
check_stdout_file "head -c separate" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -c 2 "$tmp/a"

want_text "$tmp/want" "1
2"
check_stdout_file "head -c attached" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -c3 "$tmp/a"

want_text "$tmp/want" "1
2
3
"
check_stdout_file "head -n attached" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -n3 "$tmp/a"

want_text "$tmp/want" ""
check_stdout_file "head -n0 prints nothing" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -n0 "$tmp/a"

want_text "$tmp/want" ""
check_stdout_file "head -c0 prints nothing" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -c0 "$tmp/a"

want_text "$tmp/want" "1
x
"
check_stdout_file "head multiple files concatenate without headers" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -n1 "$tmp/a" "$tmp/b"

want_text "$tmp/want" "1
x
"
check_stdout_file "head -c multiple files concatenate without headers" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -c2 "$tmp/a" "$tmp/b"

want_text "$tmp/want" "1
2
3
4
5
6
7
8
9
10
11
"
check_stdout_file "head count larger than file prints whole file" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -n20 "$tmp/a"

want_text "$tmp/want" "x
y
"
check_stdout_file "head -c count larger than file prints whole file" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -c20 "$tmp/b"

make_file "$tmp/nonl" "abc"
want_text "$tmp/want" "abc"
check_stdout_file "head preserves no-final-newline input" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -n1 "$tmp/nonl"

want_text "$tmp/want" "ab"
check_stdout_file "head -c preserves no-final-newline input" 0 "$tmp/want" \
	"$PISH_ROOT/bin/head" -c2 "$tmp/nonl"

finish
