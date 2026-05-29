include config.mk

COMMANDS = true false echo cat pwd basename dirname yes wc head tee mkdir rmdir touch rm
LIB_OBJS = obj/prog.o obj/error.o obj/getopt.o obj/io.o obj/xalloc.o obj/xstrtol.o obj/path.o obj/mode.o
BINS = bin/true bin/false bin/echo bin/cat bin/pwd bin/basename bin/dirname bin/yes bin/wc bin/head bin/tee bin/mkdir bin/rmdir bin/touch bin/rm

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

test: all
	sh tests/run.sh

install: all
	mkdir -p $(DESTDIR)$(PREFIX)/bin
	for c in $(COMMANDS); do cp bin/$$c $(DESTDIR)$(PREFIX)/bin/$$c; done

clean:
	rm -f $(BINS) obj/*.o

.PHONY: all test install clean
