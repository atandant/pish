ifneq ($(wildcard config.autogen.mk),)
CONFIG ?= config.autogen.mk
else
CONFIG ?= config.mk
endif
include $(CONFIG)

DEPFLAGS ?= -MMD -MP

# Canonical-compiler portability gate.  `make test` builds and links the whole
# tree under the ACK linux386 profile before running the gcc test suite, so a
# regression like a syscall wrapper missing from the compat layer fails loudly
# instead of slipping past the host build.  When the ACK compiler is absent the
# gate is skipped with a clear notice rather than silently treated as passed.
ACK_CONFIG ?= config.ack-linux386.mk
ACK_CC ?= toolchain/ack/bin/ack

COMMANDS = true false echo cat pwd basename dirname yes wc head tee mkdir rmdir touch rm ls chmod
LIB_OBJS = obj/prog.o obj/error.o obj/getopt.o obj/io.o obj/xalloc.o obj/xstrtol.o obj/path.o obj/mode.o obj/dir.o obj/stat.o obj/time.o obj/idname.o $(COMPAT_OBJS)
BINS = bin/true bin/false bin/echo bin/cat bin/pwd bin/basename bin/dirname bin/yes bin/wc bin/head bin/tee bin/mkdir bin/rmdir bin/touch bin/rm bin/ls bin/chmod
LINK_SRCS ?=
BWRAP_TEST ?= true

# Library test helpers built only for `make test`; never installed.
# See SPEC §42 (library unit tests).
TEST_SRCS = tests/src/t_parse_mode.c tests/src/t_apply_mode.c tests/src/t_fmt_mode.c tests/src/t_fmt_time.c tests/src/t_dir.c tests/src/t_idname.c tests/src/t_compat.c
TEST_BINS = $(TEST_SRCS:tests/src/%.c=tests/bin/%)

all: $(BINS)

bin/%: obj/%.o $(LIB_OBJS)
	mkdir -p bin
	$(CC) $(LDFLAGS) -o $@ $(LINK_SRCS) obj/$*.o $(LIB_OBJS)

obj/%.o: src/%.c
	mkdir -p obj
	$(CC) $(CFLAGS) $(DEPFLAGS) -c -o $@ src/$*.c

obj/%.o: lib/%.c
	mkdir -p obj
	$(CC) $(CFLAGS) $(DEPFLAGS) -c -o $@ lib/$*.c

obj/compat/ack-linux386/%.o: lib/compat/ack-linux386/%.c
	mkdir -p obj/compat/ack-linux386
	$(CC) $(CFLAGS) $(DEPFLAGS) -c -o $@ lib/compat/ack-linux386/$*.c

tests/bin/%: tests/obj/%.o $(LIB_OBJS)
	mkdir -p tests/bin
	$(CC) $(LDFLAGS) -o $@ $(LINK_SRCS) tests/obj/$*.o $(LIB_OBJS)

tests/obj/%.o: tests/src/%.c
	mkdir -p tests/obj
	$(CC) $(CFLAGS) $(DEPFLAGS) -c -o $@ tests/src/$*.c

# Build and link the whole tree under the canonical ACK profile.  A failure
# here (for example "Undefined: _umask") means a command reached for an
# interface the compat layer does not provide; that must block the suite.
ack-gate:
	@if test -x "$(ACK_CC)"; then \
		echo "=== ACK linux386 portability gate ==="; \
		$(MAKE) CONFIG=$(ACK_CONFIG) clean || exit 1; \
		$(MAKE) CONFIG=$(ACK_CONFIG) all || { \
			echo "=== ACK gate: FAILED ===" >&2; exit 1; }; \
		$(MAKE) CONFIG=$(ACK_CONFIG) clean || exit 1; \
		echo "=== ACK gate: ok ==="; \
	else \
		echo "=== ACK gate: SKIPPED ($(ACK_CC) not found; ACK NOT verified) ==="; \
	fi

test: ack-gate
	@$(MAKE) all $(TEST_BINS)
	@case "$(BWRAP_TEST)" in \
		true) sh tests/bwrap-test.sh ;; \
		false) sh tests/run.sh ;; \
		*) echo "BWRAP_TEST must be true or false" >&2; exit 2 ;; \
	esac

install: all
	mkdir -p $(DESTDIR)$(PREFIX)/bin
	for c in $(COMMANDS); do cp bin/$$c $(DESTDIR)$(PREFIX)/bin/$$c; done

clean:
	rm -f $(BINS) obj/*.o obj/*.d obj/compat/ack-linux386/*.o \
		obj/compat/ack-linux386/*.d $(TEST_BINS) tests/obj/*.o tests/obj/*.d

configure probe:
	sh check-cc.sh > config.autogen.mk

help:
	@echo "pish make targets"
	@echo ""
	@echo "  make, make all     build all utilities under bin/"
	@echo "  make test          run the ACK portability gate, then the test suite"
	@echo "  make ack-gate      build+link the tree under ACK (skipped if absent)"
	@echo "  make install       install binaries to \$$(DESTDIR)\$$(PREFIX)/bin"
	@echo "  make clean         remove binaries, objects, and .d dependency files"
	@echo "  make help          show this message"
	@echo "  make configure     write config.autogen.mk from check-cc.sh probes"
	@echo "  make probe         alias for make configure"
	@echo ""
	@echo "Variables:"
	@echo "  CONFIG=<file>      config.mk (default), config.gcc.mk, config.tcc.mk,"
	@echo "                     config.ack-linux386.mk, or config.autogen.mk"
	@echo "  BWRAP_TEST=true    run tests inside bubblewrap (default)"
	@echo "  BWRAP_TEST=false   run tests directly on the host"
	@echo "  DESTDIR=           install staging root (optional)"
	@echo "  PREFIX=            install prefix from the active config (default /usr/local)"
	@echo ""
	@echo "Examples:"
	@echo "  make test"
	@echo "  make CONFIG=config.tcc.mk test"
	@echo "  make CONFIG=config.ack-linux386.mk clean all test"
	@echo "  make configure && make CONFIG=config.autogen.mk test"

.PHONY: all ack-gate test install clean configure probe help

-include $(wildcard obj/*.d)
-include $(wildcard obj/compat/ack-linux386/*.d)
-include $(wildcard tests/obj/*.d)
