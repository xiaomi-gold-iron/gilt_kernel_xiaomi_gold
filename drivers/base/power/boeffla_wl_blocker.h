/* SPDX-License-Identifier: GPL-2.0 */
#ifndef _BOEFFLA_WL_BLOCKER_H
#define _BOEFFLA_WL_BLOCKER_H

#include <linux/types.h>

#define BOEFFLA_WL_BLOCKER_VERSION "1.1.0"
#define BOEFFLA_WL_MAX_LIST_LEN    4096

#ifdef CONFIG_BOEFFLA_WL_BLOCKER
bool boeffla_wl_blocked(const char *name);
#else
static inline bool boeffla_wl_blocked(const char *name)
{
	return false;
}
#endif

#endif /* _BOEFFLA_WL_BLOCKER_H */
