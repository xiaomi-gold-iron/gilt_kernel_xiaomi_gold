LINUXINCLUDE := $(DEVCIE_MODULES_INCLUDE) $(LINUXINCLUDE)
# SPDX-License-Identifier: GPL-2.0

ifneq ($(wildcard $(if $(filter /%,$(src)),,$(srctree)/)$(src)/mtk-vmm-spm-mt6989.c),)
obj-$(CONFIG_MTK_VMM_SPM_MT6989) += mtk-vmm-spm-mt6989.o
endif
ifneq ($(wildcard $(if $(filter /%,$(src)),,$(srctree)/)$(src)/mtk-vmm-spm.c),)
obj-$(CONFIG_MTK_VMM_SPM) += mtk-vmm-spm.o
endif

