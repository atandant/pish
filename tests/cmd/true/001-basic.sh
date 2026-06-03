#!/bin/sh

PISH_TEST_NAME=true-basic
. "$PISH_TEST_LIB"

check_empty_output "true no operands" 0 "$PISH_ROOT/bin/true"
check_empty_output "true ignores ordinary operands" 0 "$PISH_ROOT/bin/true" alpha beta
check_empty_output "true ignores option-looking operands" 0 "$PISH_ROOT/bin/true" --help --bad-option x

finish
