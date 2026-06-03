#!/bin/bash

PISH_TEST_NAME=true-false
. "$PISH_TEST_LIB"

check_empty_output "true no operands" 0 "$PISH_ROOT/bin/true"
check_empty_output "true ignores option-looking operands" 0 "$PISH_ROOT/bin/true" --help --bad-option x
check_empty_output "false no operands" 1 "$PISH_ROOT/bin/false"
check_empty_output "false ignores option-looking operands" 1 "$PISH_ROOT/bin/false" --help --bad-option x

finish
