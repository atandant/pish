#!/bin/sh

PISH_TEST_NAME=basename-errors
. "$PISH_TEST_LIB"

check_status_stderr "basename missing operand" 2 "$PISH_ROOT/bin/basename"
check_status_stderr "basename extra operand" 2 "$PISH_ROOT/bin/basename" a b c
check_dev_full "basename reports stdout failure" 1 "$PISH_ROOT/bin/basename" file

finish
