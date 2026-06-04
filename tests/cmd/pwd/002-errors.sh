#!/bin/sh

PISH_TEST_NAME=pwd-errors
. "$PISH_TEST_LIB"

check_status_stderr "pwd rejects extra operand" 2 "$PISH_ROOT/bin/pwd" x
check_status_stderr "pwd rejects unknown option" 2 "$PISH_ROOT/bin/pwd" -x
check_dev_full "pwd reports stdout failure" 1 "$PISH_ROOT/bin/pwd"

finish
