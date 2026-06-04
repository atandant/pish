#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
# packagezip.sh: Build pish.zip (gzip-compressed tar) for distribution.
# Omits hidden directories and paths listed in .gitignore.

set -eu

root=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
name=$(basename "$root")
parent=$(dirname "$root")
out="$root/pish.zip"
excl=$(mktemp "${TMPDIR:-/tmp}/pish-package-excludes.XXXXXX")

cleanup() {
	rm -f "$excl"
}
trap cleanup EXIT HUP INT TERM

rm -f "$out"

# Never pack the archive we are writing.
printf '%s\n' "$name/pish.zip" >>"$excl"

# Hidden directories only (.git, .codex, ...); leave dotfiles like .gitignore.
find "$root" -type d -name '.*' ! -path "$root" | while IFS= read -r dir; do
	rel=${dir#"$root"/}
	printf '%s\n' "$name/$rel" >>"$excl"
done

if test -r "$root/.gitignore"; then
	while IFS= read -r line || test -n "$line"; do
		case $line in
		''|'#'*) continue ;;
		esac
		printf '%s\n' "$name/$line" >>"$excl"
		# Also drop the directory when .gitignore only lists dir/*
		case $line in
		*'/*') printf '%s\n' "$name/${line%/*}" >>"$excl" ;;
		*obj*.o) printf '%s\n' "$name/tests/obj" >>"$excl" ;;
		esac
	done <"$root/.gitignore"
fi

cd "$parent"
tar --exclude-from="$excl" -czf "$out" "$name"

printf 'created %s\n' "$out"
