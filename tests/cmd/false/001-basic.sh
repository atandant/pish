#!/bin/sh

PISH_TEST_NAME=false-basic
. "$PISH_TEST_LIB"

check_empty_output "false no operands" 1 "$PISH_ROOT/bin/false"
check_empty_output "false ignores ordinary operands" 1 "$PISH_ROOT/bin/false" alpha beta
check_empty_output "false ignores option-looking operands" 1 "$PISH_ROOT/bin/false" --help --bad-option x

finish
