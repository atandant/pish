#!/bin/sh

PISH_TEST_NAME=echo-errors
. "$PISH_TEST_LIB"

check_dev_full "echo reports stdout failure" 1 "$PISH_ROOT/bin/echo" hello

finish
