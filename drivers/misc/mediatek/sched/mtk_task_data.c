// SPDX-License-Identifier: GPL-2.0
/*
 * Per-task mtk_task sidecar storage for 6.12 GKI android_vendor_data1[6] limit.
 */
#include <linux/init.h>
#include <linux/module.h>
#include <linux/rcupdate.h>
#include <linux/sched.h>
#include <linux/sched/signal.h>
#include <linux/slab.h>
#include <sched/sched.h>
#include <trace/hooks/sched.h>
#include "common.h"

static struct kmem_cache *mtk_task_cache;
static struct mtk_task mtk_task_fallback;

static struct mtk_task *mtk_task_alloc(struct task_struct *p, gfp_t gfp)
{
	struct mtk_task *mt, *prev;

	if (unlikely(!p))
		return &mtk_task_fallback;

	mt = (struct mtk_task *)(uintptr_t)READ_ONCE(p->android_vendor_data1[0]);
	if (likely(mt))
		return mt;

	if (unlikely(!mtk_task_cache))
		return &mtk_task_fallback;

	mt = kmem_cache_zalloc(mtk_task_cache, gfp);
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

struct mtk_task *mtk_task_ensure(struct task_struct *p)
{
	/*
	 * Callers frequently hold rq->__lock (raw_spinlock_t). Avoid
	 * __GFP_KSWAPD_RECLAIM so the page allocator never wakes kswapd and
	 * recursively re-enters scheduler locks.
	 */
	return mtk_task_alloc(p, __GFP_HIGH | __GFP_NOWARN);
}
EXPORT_SYMBOL_GPL(mtk_task_ensure);

static void mtk_dup_task_struct_hook(void *unused, struct task_struct *tsk,
				     struct task_struct *orig)
{
	struct mtk_task *mt;

	WRITE_ONCE(tsk->android_vendor_data1[0], 0);
	if (unlikely(!mtk_task_cache))
		return;

	mt = kmem_cache_zalloc(mtk_task_cache, GFP_KERNEL);
	if (likely(mt)) {
		mt->task = tsk;
		WRITE_ONCE(tsk->android_vendor_data1[0], (u64)(uintptr_t)mt);
	}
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
	struct task_struct *g, *p;
	int cpu, ret;

	mtk_task_cache = KMEM_CACHE(mtk_task, SLAB_HWCACHE_ALIGN);
	if (!mtk_task_cache)
		return -ENOMEM;

	ret = register_trace_android_vh_dup_task_struct(mtk_dup_task_struct_hook, NULL);
	if (ret)
		pr_warn("mtk_task_data: register dup_task_struct failed: %d\n", ret);

	ret = register_trace_android_vh_free_task(mtk_free_task_hook, NULL);
	if (ret)
		pr_warn("mtk_task_data: register free_task failed: %d\n", ret);

	for_each_possible_cpu(cpu) {
		struct rq *rq = cpu_rq(cpu);

		if (rq && rq->idle)
			mtk_task_alloc(rq->idle, GFP_KERNEL);
	}

	rcu_read_lock();
	for_each_process_thread(g, p)
		mtk_task_alloc(p, __GFP_HIGH | __GFP_NOWARN);
	rcu_read_unlock();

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
