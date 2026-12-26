// SPDX-License-Identifier: GPL-2.0
/*
 * Author: andip71, 28.08.2017
 *
 * Generic wakelock blocker interface matching the Boeffla sysfs API
 * (/sys/class/misc/boeffla_wakelock_blocker/).
 */

#include <linux/atomic.h>
#include <linux/device.h>
#include <linux/init.h>
#include <linux/kernel.h>
#include <linux/miscdevice.h>
#include <linux/spinlock.h>
#include <linux/string.h>
#include <linux/sysfs.h>

#include "boeffla_wl_blocker.h"

#define BOEFFLA_WL_DEFAULT_LIST ""

static char list_wl[BOEFFLA_WL_MAX_LIST_LEN];
static char list_wl_default[BOEFFLA_WL_MAX_LIST_LEN] = BOEFFLA_WL_DEFAULT_LIST;
static char list_wl_search[BOEFFLA_WL_MAX_LIST_LEN * 2 + 4];
static DEFINE_RWLOCK(wl_list_lock);
static bool wl_blocker_active;
static atomic64_t wl_blocked_count = ATOMIC64_INIT(0);

static size_t append_sanitized_tokens(char *dst, size_t dst_cap, size_t pos,
				      const char *src)
{
	const char *p = src;

	while (*p) {
		const char *end;
		size_t tok_len;

		while (*p == ';' || *p == ' ' || *p == '\t' ||
		       *p == '\r' || *p == '\n')
			p++;
		if (!*p)
			break;

		end = p;
		while (*end && *end != ';' && *end != '\r' && *end != '\n')
			end++;

		tok_len = end - p;
		while (tok_len && (p[tok_len - 1] == ' ' || p[tok_len - 1] == '\t'))
			tok_len--;

		if (tok_len && pos + tok_len + 2 < dst_cap) {
			if (pos == 0)
				dst[pos++] = ';';
			memcpy(dst + pos, p, tok_len);
			pos += tok_len;
			dst[pos++] = ';';
		}
		p = end;
	}
	dst[pos] = '\0';
	return pos;
}

static void rebuild_wl_search_locked(void)
{
	size_t pos = 0;

	list_wl_search[0] = '\0';
	pos = append_sanitized_tokens(list_wl_search, sizeof(list_wl_search),
				      pos, list_wl);
	pos = append_sanitized_tokens(list_wl_search, sizeof(list_wl_search),
				      pos, list_wl_default);
	WRITE_ONCE(wl_blocker_active, pos > 0);
}

bool boeffla_wl_blocked(const char *name)
{
	unsigned long flags;
	size_t name_len;
	const char *p;
	bool blocked = false;

	if (likely(!READ_ONCE(wl_blocker_active)) || !name || !*name)
		return false;

	name_len = strlen(name);

	read_lock_irqsave(&wl_list_lock, flags);
	p = list_wl_search;
	while (*p == ';') {
		const char *start = p + 1;
		const char *end = strchr(start, ';');

		if (!end)
			break;
		if ((size_t)(end - start) == name_len &&
		    !memcmp(start, name, name_len)) {
			blocked = true;
			break;
		}
		p = end;
	}
	read_unlock_irqrestore(&wl_list_lock, flags);

	if (blocked)
		atomic64_inc(&wl_blocked_count);

	return blocked;
}

static ssize_t store_wl_list(char *dst, const char *buf, size_t count)
{
	unsigned long flags;
	size_t copy_len;

	if (count >= BOEFFLA_WL_MAX_LIST_LEN)
		return -EINVAL;

	copy_len = count;
	while (copy_len && (buf[copy_len - 1] == '\n' || buf[copy_len - 1] == '\r'))
		copy_len--;

	write_lock_irqsave(&wl_list_lock, flags);
	memcpy(dst, buf, copy_len);
	dst[copy_len] = '\0';
	rebuild_wl_search_locked();
	write_unlock_irqrestore(&wl_list_lock, flags);

	return count;
}

static ssize_t wakelock_blocker_show(struct device *dev,
				     struct device_attribute *attr, char *buf)
{
	unsigned long flags;
	ssize_t ret;

	read_lock_irqsave(&wl_list_lock, flags);
	ret = sysfs_emit(buf, "%s\n", list_wl);
	read_unlock_irqrestore(&wl_list_lock, flags);

	return ret;
}

static ssize_t wakelock_blocker_store(struct device *dev,
				      struct device_attribute *attr,
				      const char *buf, size_t count)
{
	return store_wl_list(list_wl, buf, count);
}
static DEVICE_ATTR_RW(wakelock_blocker);

static ssize_t wakelock_blocker_default_show(struct device *dev,
					     struct device_attribute *attr,
					     char *buf)
{
	unsigned long flags;
	ssize_t ret;

	read_lock_irqsave(&wl_list_lock, flags);
	ret = sysfs_emit(buf, "%s\n", list_wl_default);
	read_unlock_irqrestore(&wl_list_lock, flags);

	return ret;
}

static ssize_t wakelock_blocker_default_store(struct device *dev,
					      struct device_attribute *attr,
					      const char *buf, size_t count)
{
	return store_wl_list(list_wl_default, buf, count);
}
static DEVICE_ATTR_RW(wakelock_blocker_default);

static ssize_t version_show(struct device *dev, struct device_attribute *attr,
			    char *buf)
{
	return sysfs_emit(buf, "%s\n", BOEFFLA_WL_BLOCKER_VERSION);
}
static DEVICE_ATTR_RO(version);

static ssize_t debug_show(struct device *dev, struct device_attribute *attr,
			  char *buf)
{
	unsigned long flags;
	ssize_t ret;

	read_lock_irqsave(&wl_list_lock, flags);
	ret = sysfs_emit(buf,
			 "list_wl: %s\nlist_wl_default: %s\nlist_wl_search: %s\nblocked_count: %lld\n",
			 list_wl, list_wl_default, list_wl_search,
			 (long long)atomic64_read(&wl_blocked_count));
	read_unlock_irqrestore(&wl_list_lock, flags);

	return ret;
}
static DEVICE_ATTR_RO(debug);

static struct attribute *boeffla_wl_blocker_attrs[] = {
	&dev_attr_wakelock_blocker.attr,
	&dev_attr_wakelock_blocker_default.attr,
	&dev_attr_version.attr,
	&dev_attr_debug.attr,
	NULL
};
ATTRIBUTE_GROUPS(boeffla_wl_blocker);

static struct miscdevice boeffla_wl_blocker_device = {
	.minor = MISC_DYNAMIC_MINOR,
	.name = "boeffla_wakelock_blocker",
	.groups = boeffla_wl_blocker_groups,
};

static int __init boeffla_wl_blocker_init(void)
{
	unsigned long flags;
	int ret;

	write_lock_irqsave(&wl_list_lock, flags);
	rebuild_wl_search_locked();
	write_unlock_irqrestore(&wl_list_lock, flags);

	ret = misc_register(&boeffla_wl_blocker_device);
	if (ret)
		pr_err("boeffla_wl_blocker: misc_register failed: %d\n", ret);

	return ret;
}
device_initcall(boeffla_wl_blocker_init);
