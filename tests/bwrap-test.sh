#!/bin/bash

set -u

root=${PISH_ROOT-`pwd`}

if ! cd "$root"; then
	echo "tests/bwrap-test.sh: cannot cd to test root: $root" >&2
	exit 1
fi
root=`pwd -P`

bwrap=${BWRAP-bwrap}
bwrap_path=`command -v "$bwrap" 2>/dev/null || true`
if test -z "$bwrap_path" && test "$bwrap" = bwrap; then
	bwrap_path=`command -v bubblewrap 2>/dev/null || true`
fi

if test -z "$bwrap_path"; then
	echo "tests/bwrap-test.sh: bwrap not found" >&2
	echo "tests/bwrap-test.sh: install bubblewrap or run: make test BWRAP_TEST=false" >&2
	exit 127
fi

exec "$bwrap_path" \
	--die-with-parent \
	--unshare-all \
	--new-session \
	--clearenv \
	--setenv HOME /tmp \
	--setenv PATH /bin:/usr/bin:/sbin:/usr/sbin \
	--setenv PISH_ROOT /src \
	--setenv TMPDIR /tmp \
	--setenv TZ UTC0 \
	--ro-bind "$root" /src \
	--ro-bind-try /bin /bin \
	--ro-bind-try /usr /usr \
	--ro-bind-try /lib /lib \
	--ro-bind-try /lib64 /lib64 \
	--ro-bind-try /etc /etc \
	--dir /run \
	--tmpfs /tmp \
	--dev /dev \
	--proc /proc \
	--chdir /src \
	/bin/sh tests/run.sh
