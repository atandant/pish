/* SPDX-License-Identifier: GPL-2.0-only */

#include "pish.h"

#include <grp.h>
#include <pwd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/types.h>

/*
 * uid/gid -> name cache for ls -l and similar.
 *
 * Two independent caches, each a fixed-size LRU.  Workload pattern in
 * directory listings is overwhelmingly clustered (most files share an
 * owner), so 16 slots more than covers a typical /etc, /usr/lib,
 * /var/spool listing without ever evicting.
 *
 * Negative lookups are cached as the decimal id string ("1234").  This
 * is the conventional ls fallback and means the cache always returns
 * a non-NULL printable name, so callers never branch on "not found".
 *
 * Returned pointers are valid until the next call to the same family
 * function: the next eviction can free the underlying buffer.
 *
 * The cache is process-global, not thread-safe.  pish does not use
 * threads.
 */

#define CSZ 16

struct ent {
	int valid;
	unsigned id;
	char *name;
};

static struct ent uid_cache[CSZ];
static struct ent gid_cache[CSZ];

/*
 * Move-to-front LRU.  For CSZ = 16 the shift cost is negligible and
 * avoids the bookkeeping of an index-based doubly-linked list.  On a
 * hit, returns the cached name.  On a miss, returns 0 and writes the
 * eviction slot's old name pointer to *evicted so the caller can free
 * it before installing a fresh entry.
 */
static char *
cache_lookup(cache, id)
struct ent *cache;
unsigned id;
{
	int i;
	int j;
	struct ent tmp;

	for (i = 0; i < CSZ; i++) {
		if (!cache[i].valid)
			break;
		if (cache[i].id == id) {
			if (i != 0) {
				tmp = cache[i];
				for (j = i; j > 0; j--)
					cache[j] = cache[j - 1];
				cache[0] = tmp;
			}
			return cache[0].name;
		}
	}
	return 0;
}

static char *
cache_install(cache, id, name)
struct ent *cache;
unsigned id;
char *name;
{
	int j;
	char *dup;

	dup = pish_xstrdup(name);

	/*
	 * Free the LRU slot's name (only if the slot is in use).  Shift
	 * everything down one position to open slot 0 for the new entry.
	 */
	if (cache[CSZ - 1].valid && cache[CSZ - 1].name != 0)
		free(cache[CSZ - 1].name);
	for (j = CSZ - 1; j > 0; j--)
		cache[j] = cache[j - 1];

	cache[0].valid = 1;
	cache[0].id = id;
	cache[0].name = dup;
	return cache[0].name;
}

static void
fmt_id(buf, id)
char *buf;
unsigned id;
{
	sprintf(buf, "%u", id);
}

char *
pish_uid_name(uid)
unsigned uid;
{
	char *hit;
	char buf[32];
	struct passwd *pw;
	char *src;

	hit = cache_lookup(uid_cache, uid);
	if (hit != 0)
		return hit;

	pw = getpwuid((uid_t)uid);
	if (pw != 0 && pw->pw_name != 0 && pw->pw_name[0] != '\0') {
		src = pw->pw_name;
	} else {
		fmt_id(buf, uid);
		src = buf;
	}
	return cache_install(uid_cache, uid, src);
}

char *
pish_gid_name(gid)
unsigned gid;
{
	char *hit;
	char buf[32];
	struct group *gr;
	char *src;

	hit = cache_lookup(gid_cache, gid);
	if (hit != 0)
		return hit;

	gr = getgrgid((gid_t)gid);
	if (gr != 0 && gr->gr_name != 0 && gr->gr_name[0] != '\0') {
		src = gr->gr_name;
	} else {
		fmt_id(buf, gid);
		src = buf;
	}
	return cache_install(gid_cache, gid, src);
}
