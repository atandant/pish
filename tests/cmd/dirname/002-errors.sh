#!/bin/sh

PISH_TEST_NAME=dirname-errors
. "$PISH_TEST_LIB"

check_status_stderr "dirname missing operand" 2 "$PISH_ROOT/bin/dirname"
check_status_stderr "dirname extra operand" 2 "$PISH_ROOT/bin/dirname" a b
check_dev_full "dirname reports stdout failure" 1 "$PISH_ROOT/bin/dirname" file

finish
