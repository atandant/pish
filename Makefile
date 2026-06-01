include config.mk

COMMANDS = true false echo cat pwd basename dirname yes wc head tee mkdir rmdir touch rm
LIB_OBJS = obj/prog.o obj/error.o obj/getopt.o obj/io.o obj/xalloc.o obj/xstrtol.o obj/path.o obj/mode.o obj/dir.o obj/stat.o obj/time.o obj/idname.o
BINS = bin/true bin/false bin/echo bin/cat bin/pwd bin/basename bin/dirname bin/yes bin/wc bin/head bin/tee bin/mkdir bin/rmdir bin/touch bin/rm

# Library test helpers built only for `make test`; never installed.
# See SPEC §41 (library unit tests).
TEST_SRCS = tests/src/t_parse_mode.c tests/src/t_fmt_mode.c tests/src/t_fmt_time.c tests/src/t_dir.c tests/src/t_idname.c
TEST_BINS = $(TEST_SRCS:tests/src/%.c=tests/bin/%)

all: $(BINS)

bin/%: obj/%.o $(LIB_OBJS)
	mkdir -p bin
	$(CC) $(LDFLAGS) -o $@ obj/$*.o $(LIB_OBJS)

obj/%.o: src/%.c include/pish.h
	mkdir -p obj
	$(CC) $(CFLAGS) -c -o $@ src/$*.c

obj/%.o: lib/%.c include/pish.h
	mkdir -p obj
	$(CC) $(CFLAGS) -c -o $@ lib/$*.c

tests/bin/%: tests/obj/%.o $(LIB_OBJS)
	mkdir -p tests/bin
	$(CC) $(LDFLAGS) -o $@ tests/obj/$*.o $(LIB_OBJS)

tests/obj/%.o: tests/src/%.c include/pish.h
	mkdir -p tests/obj
	$(CC) $(CFLAGS) -c -o $@ tests/src/$*.c

test: all $(TEST_BINS)
	sh tests/run.sh

install: all
	mkdir -p $(DESTDIR)$(PREFIX)/bin
	for c in $(COMMANDS); do cp bin/$$c $(DESTDIR)$(PREFIX)/bin/$$c; done

clean:
	rm -f $(BINS) obj/*.o $(TEST_BINS) tests/obj/*.o

.PHONY: all test install clean
