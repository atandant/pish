#!/bin/sh

PISH_TEST_NAME=rm-symlinks
. "$PISH_TEST_LIB"

if ln -s target "$tmp/link" 2>/dev/null; then
	make_file "$tmp/target" "target
"
	check_empty_output "rm removes symlink entry" 0 \
		"$PISH_ROOT/bin/rm" "$tmp/link"
	if test ! -e "$tmp/link" && test -f "$tmp/target"; then
		ok "rm leaves symlink target in place"
	else
		not_ok "rm leaves symlink target in place"
	fi
else
	ok "rm removes symlink entry (skipped: symlink unavailable)"
	ok "rm leaves symlink target in place (skipped: symlink unavailable)"
fi

if ln -s missing "$tmp/broken" 2>/dev/null; then
	check_empty_output "rm removes broken symlink" 0 \
		"$PISH_ROOT/bin/rm" "$tmp/broken"
	if test ! -L "$tmp/broken"; then
		ok "broken symlink entry is gone"
	else
		not_ok "broken symlink entry is gone"
	fi
else
	ok "rm removes broken symlink (skipped: symlink unavailable)"
	ok "broken symlink entry is gone (skipped: symlink unavailable)"
fi

finish
