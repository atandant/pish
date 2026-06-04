#!/bin/sh

PISH_TEST_NAME=rm-dot
. "$PISH_TEST_LIB"

(
	cd "$tmp" || exit 1
	"$PISH_ROOT/bin/rm" . >out 2>err
	got=$?
	if test "$got" -eq 1 && test -s err && test -d .; then
		exit 0
	fi
	exit 1
)
if test "$?" -eq 0; then ok "rm refuses dot"; else not_ok "rm refuses dot"; fi

mkdir "$tmp/parent"
(
	cd "$tmp/parent" || exit 1
	"$PISH_ROOT/bin/rm" .. >out 2>err
	got=$?
	if test "$got" -eq 1 && test -s err && test -d ..; then
		exit 0
	fi
	exit 1
)
if test "$?" -eq 0; then ok "rm refuses dotdot"; else not_ok "rm refuses dotdot"; fi

finish
