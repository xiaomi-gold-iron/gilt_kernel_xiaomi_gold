// SPDX-License-Identifier: GPL-2.0
/*
 * Per-task mtk_task sidecar storage for 6.12 GKI android_vendor_data1[6] limit.
 */
#include <linux/init.h>
#include <linux/module.h>
#include <linux/sched.h>
#include <linux/slab.h>
#include <trace/hooks/sched.h>
#include "common.h"

static struct kmem_cache *mtk_task_cache;
static struct mtk_task mtk_task_fallback;

struct mtk_task *mtk_task_ensure(struct task_struct *p)
{
	struct mtk_task *mt, *prev;

	if (unlikely(!p))
		return &mtk_task_fallback;

	mt = (struct mtk_task *)(uintptr_t)READ_ONCE(p->android_vendor_data1[0]);
	if (likely(mt))
		return mt;

	if (unlikely(!mtk_task_cache))
		return &mtk_task_fallback;

	mt = kmem_cache_zalloc(mtk_task_cache, GFP_ATOMIC);
	if (unlikely(!mt))
		return &mtk_task_fallback;

	mt->task = p;
	prev = (struct mtk_task *)(uintptr_t)cmpxchg(&p->android_vendor_data1[0],
						     0, (u64)(uintptr_t)mt);
	if (unlikely(prev)) {
		kmem_cache_free(mtk_task_cache, mt);
		return prev;
	}

	return mt;
}
EXPORT_SYMBOL_GPL(mtk_task_ensure);

static void mtk_dup_task_struct_hook(void *unused, struct task_struct *tsk,
				     struct task_struct *orig)
{
	WRITE_ONCE(tsk->android_vendor_data1[0], 0);
}

static void mtk_free_task_hook(void *unused, struct task_struct *tsk)
{
	struct mtk_task *mt;

	mt = (struct mtk_task *)(uintptr_t)xchg(&tsk->android_vendor_data1[0], 0);
	if (mt && mt != &mtk_task_fallback && mtk_task_cache)
		kmem_cache_free(mtk_task_cache, mt);
}

static int __init mtk_task_data_init(void)
{
	int ret;

	mtk_task_cache = KMEM_CACHE(mtk_task, SLAB_HWCACHE_ALIGN);
	if (!mtk_task_cache)
		return -ENOMEM;

	ret = register_trace_android_vh_dup_task_struct(mtk_dup_task_struct_hook, NULL);
	if (ret)
		pr_warn("mtk_task_data: register dup_task_struct failed: %d\n", ret);

	ret = register_trace_android_vh_free_task(mtk_free_task_hook, NULL);
	if (ret)
		pr_warn("mtk_task_data: register free_task failed: %d\n", ret);

	return 0;
}

static void __exit mtk_task_data_exit(void)
{
	unregister_trace_android_vh_dup_task_struct(mtk_dup_task_struct_hook, NULL);
	unregister_trace_android_vh_free_task(mtk_free_task_hook, NULL);
	tracepoint_synchronize_unregister();
}

module_init(mtk_task_data_init);
module_exit(mtk_task_data_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("MediaTek per-task scheduler vendor data helper");
