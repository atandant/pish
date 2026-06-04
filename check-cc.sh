#!/bin/sh
# check-cc.sh: Probe compiler capabilities, headers, and libc symbols.
# This script prints Makefile-compatible variable assignments to stdout.

set -u

# 1. Best compiler selection
if [ -n "${CC:-}" ]; then
	COMPILERS="$CC"
else
	COMPILERS="gcc tcc cc"
fi

SELECTED_CC=""
mkdir -p tests/tmp

for cc_candidate in $COMPILERS; do
	if command -v "$cc_candidate" >/dev/null 2>&1; then
		# Verify the compiler can compile and link a minimal program
		echo "int main() { return 0; }" > tests/tmp/probe_test.c
		if "$cc_candidate" -o tests/tmp/probe_test tests/tmp/probe_test.c >/dev/null 2>&1; then
			SELECTED_CC="$cc_candidate"
			break
		fi
	fi
done

if [ -z "$SELECTED_CC" ]; then
	echo "Error: No working C compiler found." >&2
	# Clean up and exit
	rm -f tests/tmp/probe_test.c tests/tmp/probe_test
	exit 1
fi

CC="$SELECTED_CC"
rm -f tests/tmp/probe_test.c tests/tmp/probe_test

# Initialize flags
CFLAGS="-Iinclude"
LDFLAGS=""
COMPAT_OBJS=""
LINK_SRCS=""

# 2. Probe compile-only support for ACK-compatible C syntax (K&R function definitions)
echo "int test_kr(a, b) int a; int b; { return a + b; } int main() { return test_kr(1, 2) == 3 ? 0 : 1; }" > tests/tmp/probe_syntax.c
SYNTAX_SUPPORT=0
if $CC $CFLAGS -c -o tests/tmp/probe_syntax.o tests/tmp/probe_syntax.c >/dev/null 2>&1; then
	SYNTAX_SUPPORT=1
fi
rm -f tests/tmp/probe_syntax.c tests/tmp/probe_syntax.o

# 3. Detect compiler macro identifiers to check for ack-linux386
echo "#if defined(__ACK__)" > tests/tmp/probe_macros.c
echo "IS_ACK" >> tests/tmp/probe_macros.c
echo "#endif" >> tests/tmp/probe_macros.c
echo "#if defined(__linux__)" >> tests/tmp/probe_macros.c
echo "IS_LINUX" >> tests/tmp/probe_macros.c
echo "#endif" >> tests/tmp/probe_macros.c
echo "#if defined(__i386__) || defined(__i386) || defined(__386__)" >> tests/tmp/probe_macros.c
echo "IS_I386" >> tests/tmp/probe_macros.c
echo "#endif" >> tests/tmp/probe_macros.c

MACRO_OUT=$($CC -E tests/tmp/probe_macros.c 2>/dev/null)
rm -f tests/tmp/probe_macros.c

IS_ACK=0
IS_LINUX=0
IS_I386=0
case "$MACRO_OUT" in
	*IS_ACK*) IS_ACK=1 ;;
esac
case "$MACRO_OUT" in
	*IS_LINUX*) IS_LINUX=1 ;;
esac
case "$MACRO_OUT" in
	*IS_I386*) IS_I386=1 ;;
esac

TARGET_ACK_LINUX386=0
case "$CC" in
	*ack*) TARGET_ACK_LINUX386=1 ;;
esac
if [ $IS_ACK -eq 1 ] && [ $IS_LINUX -eq 1 ] && [ $IS_I386 -eq 1 ]; then
	TARGET_ACK_LINUX386=1
fi

# 4. Probe header availability
HEADERS="dirent.h errno.h fcntl.h grp.h pwd.h sys/stat.h sys/types.h unistd.h utime.h"
MISSING_HEADERS=""
for hdr in $HEADERS; do
	hdr_macro=$(echo "$hdr" | tr '/.' '__' | tr 'a-z' 'A-Z')
	echo "#include <$hdr>" > tests/tmp/probe_hdr.c
	echo "int main() { return 0; }" >> tests/tmp/probe_hdr.c
	if $CC $CFLAGS -c -o tests/tmp/probe_hdr.o tests/tmp/probe_hdr.c >/dev/null 2>&1; then
		CFLAGS="$CFLAGS -DHAS_$hdr_macro"
	else
		MISSING_HEADERS="$MISSING_HEADERS $hdr"
	fi
	rm -f tests/tmp/probe_hdr.c tests/tmp/probe_hdr.o
done

# 5. Probe link support
SYMBOLS="open close read write unlink rmdir getcwd stat mkdir chmod utime readlink opendir readdir closedir getpwuid getgrgid"
MISSING_SYMBOLS=""
for sym in $SYMBOLS; do
	sym_macro=$(echo "$sym" | tr 'a-z' 'A-Z')
	echo "char $sym(); int main() { char (*f)() = $sym; return f ? 0 : 1; }" > tests/tmp/probe_sym.c
	if $CC $CFLAGS $LDFLAGS -o tests/tmp/probe_sym tests/tmp/probe_sym.c >/dev/null 2>&1; then
		CFLAGS="$CFLAGS -DHAS_$sym_macro"
	else
		MISSING_SYMBOLS="$MISSING_SYMBOLS $sym"
	fi
	rm -f tests/tmp/probe_sym.c tests/tmp/probe_sym
done

# 6. Apply compatibility layers if needed
# When headers or libc symbols are missing, only the ack-linux386 profile is
# wired today: compat headers shadow system includes and COMPAT_OBJS supply
# syscall-level stubs.  Other compilers get a warning and no compat objects.
NEED_COMPAT=0
if [ -n "$MISSING_HEADERS" ] || [ -n "$MISSING_SYMBOLS" ]; then
	NEED_COMPAT=1
fi

if [ $NEED_COMPAT -eq 1 ]; then
	if [ $TARGET_ACK_LINUX386 -eq 1 ]; then
		# Prepend the compat header path to shadow system headers
		CFLAGS="-Iinclude/compat/ack-linux386 $CFLAGS"
		
		# Map missing components to ack-linux386 wrappers
		case "$MISSING_HEADERS" in
			*dirent.h*)
				COMPAT_OBJS="$COMPAT_OBJS obj/compat/ack-linux386/dirent.o"
				;;
		esac
		case "$MISSING_SYMBOLS" in
			*stat*|*lstat*|*fstat*|*mkdir*|*chmod*)
				COMPAT_OBJS="$COMPAT_OBJS obj/compat/ack-linux386/sysstat.o"
				;;
		esac
		case "$MISSING_SYMBOLS" in
			*rmdir*|*utime*|*getcwd*|*readlink*)
				COMPAT_OBJS="$COMPAT_OBJS obj/compat/ack-linux386/sysunix.o"
				;;
		esac
		case "$MISSING_SYMBOLS" in
			*getpwuid*|*getgrgid*)
				COMPAT_OBJS="$COMPAT_OBJS obj/compat/ack-linux386/idlookup.o"
				;;
		esac
		
		LINK_SRCS="lib/compat/ack-linux386/ackrt.c"
	else
		echo "# Warning: Compatibility needed but compiler target could not be mapped to supported compat layers"
	fi
fi

# 7. Probe -MMD dependency generation (gcc/tcc style)
DEPFLAGS=""
echo "int main(void) { return 0; }" > tests/tmp/probe_dep.c
if $CC $CFLAGS -MMD -MP -c -o tests/tmp/probe_dep.o tests/tmp/probe_dep.c >/dev/null 2>&1; then
	DEPFLAGS="-MMD -MP"
fi
rm -f tests/tmp/probe_dep.c tests/tmp/probe_dep.o tests/tmp/probe_dep.d

# Clean up tests/tmp if empty, or just clean up our files
rmdir tests/tmp 2>/dev/null || true

# 8. Print Makefile variables
echo "# Generated by check-cc.sh on $(date)"
echo "CC = $CC"
echo "CFLAGS = $CFLAGS"
echo "LDFLAGS = $LDFLAGS"
echo "COMPAT_OBJS = $COMPAT_OBJS"
echo "LINK_SRCS = $LINK_SRCS"
echo "DEPFLAGS = $DEPFLAGS"
echo "PREFIX = /usr/local"
