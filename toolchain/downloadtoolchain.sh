#!/bin/sh
# SPDX-License-Identifier: GPL-2.0-only
#
# Bootstrap upstream ACK for the pish linux386 profile.
# Installs into toolchain/ack (see config.ack-linux386.mk).
# Not invoked by the default pish Makefile.

set -eu

ACK_REPO="${ACK_REPO-https://github.com/davidgiven/ack.git}"
ACK_COMMIT="${ACK_COMMIT-cd8805a0ad462c120ef394225c73ce725d271740}"

root=$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)
prefix="$root/toolchain/ack"
srcdir="$root/toolchain/temp/ack-src"
smoke_c="$root/toolchain/temp/ack-smoke.c"
smoke_bin="$root/toolchain/temp/ack-smoke"

need() {
	if ! command -v "$1" >/dev/null 2>&1; then
		echo "downloadtoolchain.sh: missing required tool: $1" >&2
		exit 1
	fi
}

need git
need make
need gcc
need flex
need bison
need python3
need lua

if ! lua -e 'require("posix")' >/dev/null 2>&1; then
	echo "downloadtoolchain.sh: lua-posix is required (lua -e 'require(\"posix\")')" >&2
	exit 1
fi

ack_smoke_ok() {
	test -x "$prefix/bin/ack" || return 1
	printf '%s\n' 'int main(void) { return 0; }' >"$smoke_c"
	if ! "$prefix/bin/ack" -mlinux386 -ansi -o "$smoke_bin" "$smoke_c" >/dev/null 2>&1; then
		return 1
	fi
	"$smoke_bin" >/dev/null 2>&1
}

if ack_smoke_ok; then
	echo "downloadtoolchain.sh: toolchain/ack already passes smoke test"
	exit 0
fi

mkdir -p "$root/toolchain/temp"

if test ! -d "$srcdir/.git"; then
	echo "downloadtoolchain.sh: cloning $ACK_REPO"
	git clone "$ACK_REPO" "$srcdir"
fi

(
	cd "$srcdir"
	if test -n "$ACK_COMMIT"; then
		git fetch origin 2>/dev/null || true
		git checkout "$ACK_COMMIT"
	fi
)

ack_mk="$srcdir/Makefile"
if test ! -f "$ack_mk"; then
	echo "downloadtoolchain.sh: ACK Makefile not found under $srcdir" >&2
	exit 1
fi

# Upstream forbids PLATS= on the command line; edit the Makefile in-tree.
tmp=$(mktemp "${TMPDIR:-/tmp}/pish-ack-mk.XXXXXX")
trap 'rm -f "$tmp"' EXIT HUP INT TERM

sed \
	-e "s|^PREFIX ?= /opt/pkg/ack|PREFIX ?= $prefix|" \
	-e 's|^PLATS = all|PLATS = linux386|' \
	"$ack_mk" >"$tmp"
mv "$tmp" "$ack_mk"
trap - EXIT HUP INT TERM

echo "downloadtoolchain.sh: building ACK (PLATS=linux386, PREFIX=$prefix)"
(
	cd "$srcdir"
	make -j"${ACK_JOBS-$(nproc 2>/dev/null || echo 1)}"
	make install
)

if ! ack_smoke_ok; then
	echo "downloadtoolchain.sh: ACK smoke test failed after install" >&2
	exit 1
fi

echo "downloadtoolchain.sh: installed ACK at $prefix (commit $ACK_COMMIT)"
