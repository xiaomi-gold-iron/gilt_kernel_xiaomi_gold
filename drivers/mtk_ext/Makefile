# SPDX-License-Identifier: GPL-2.0
LINUXINCLUDE := $(DEVCIE_MODULES_INCLUDE) $(LINUXINCLUDE)
export MTK_PLATFORM := mt6833
export MTK_PLATFORM_WMT := mt6833
export MTK_KERNEL_MODULES_PATH := $(abs_srctree)/drivers/mtk_ext
export MTK_KERNEL_MODULES_OUT := $(abs_srctree)/drivers/mtk_ext
export BT_PLATFORM := connac1x
export SEGMENT := SP
export BUILD_RULE := OOT
export CONFIG_MALI_MEMORY_GROUP_MANAGER := y
export CONFIG_MALI_PROTECTED_MEMORY_ALLOCATOR := y

obj-y += connectivity/common/
obj-y += connectivity/bt/mt66xx/wmt/
obj-y += connectivity/fmradio/Build/mt6631_6635/
obj-y += connectivity/gps/gps_stp/
obj-y += connectivity/wlan/adaptor/build/connac1x/
obj-y += connectivity/wlan/core/gen4m/
obj-y += gpu/mt6833/
obj-y += fpsgo_cus/
obj-y += met_drv_v3/
obj-y += met_drv_v3/met_api/
obj-y += sched_cus/
