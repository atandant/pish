#!/bin/bash

PISH_TEST_NAME=basename-dirname
. "$PISH_TEST_LIB"

check_stdout "basename simple" "file
" "$PISH_ROOT/bin/basename" /tmp/file
check_stdout "basename suffix" "file
" "$PISH_ROOT/bin/basename" /tmp/file.c .c
check_stdout "basename does not remove whole name as suffix" "file
" "$PISH_ROOT/bin/basename" file file
check_stdout "basename strips trailing slashes" "file
" "$PISH_ROOT/bin/basename" /tmp/file///
check_stdout "basename all slashes" "/
" "$PISH_ROOT/bin/basename" ///
check_stdout "basename empty path" ".
" "$PISH_ROOT/bin/basename" ""
check_status_stderr "basename missing operand" 2 "$PISH_ROOT/bin/basename"
check_status_stderr "basename extra operand" 2 "$PISH_ROOT/bin/basename" a b c
check_dev_full "basename reports stdout failure" 1 "$PISH_ROOT/bin/basename" file

check_stdout "dirname simple" "/tmp
" "$PISH_ROOT/bin/dirname" /tmp/file
check_stdout "dirname no slash" ".
" "$PISH_ROOT/bin/dirname" file
check_stdout "dirname root" "/
" "$PISH_ROOT/bin/dirname" /
check_stdout "dirname trailing slashes" "/tmp
" "$PISH_ROOT/bin/dirname" /tmp/file///
check_stdout "dirname empty path" ".
" "$PISH_ROOT/bin/dirname" ""
check_status_stderr "dirname missing operand" 2 "$PISH_ROOT/bin/dirname"
check_status_stderr "dirname extra operand" 2 "$PISH_ROOT/bin/dirname" a b
check_dev_full "dirname reports stdout failure" 1 "$PISH_ROOT/bin/dirname" file

finish
