#!/bin/sh

PISH_TEST_NAME=basename-paths
. "$PISH_TEST_LIB"

want_text "$tmp/want" "foo.bar
"
check_stdout_file "basename keeps name when suffix does not match" 0 "$tmp/want" \
	"$PISH_ROOT/bin/basename" /tmp/foo.bar .txt

want_text "$tmp/want" "foo
"
check_stdout_file "basename keeps name when suffix is longer than name" 0 "$tmp/want" \
	"$PISH_ROOT/bin/basename" foo .longer

want_text "$tmp/want" "tail
"
check_stdout_file "basename nested path" 0 "$tmp/want" \
	"$PISH_ROOT/bin/basename" /a/b/c/tail

want_text "$tmp/want" "name
"
check_stdout_file "basename suffix equal to whole name is kept" 0 "$tmp/want" \
	"$PISH_ROOT/bin/basename" name name

finish
