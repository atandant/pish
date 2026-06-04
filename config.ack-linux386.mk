# Explicit ACK linux386 profile (see docs/toolchains.txt and docs/ack-bootstrap.txt).
CC = toolchain/ack/bin/ack
CFLAGS = -mlinux386 -ansi -Iinclude/compat/ack-linux386 -Iinclude
LDFLAGS = -mlinux386
PREFIX = /usr/local

COMPAT_OBJS = \
	obj/compat/ack-linux386/dirent.o \
	obj/compat/ack-linux386/sysstat.o \
	obj/compat/ack-linux386/sysunix.o \
	obj/compat/ack-linux386/idlookup.o

LINK_SRCS = lib/compat/ack-linux386/ackrt.c

# ACK does not use gcc-style -MMD dependency generation in this profile.
DEPFLAGS =
