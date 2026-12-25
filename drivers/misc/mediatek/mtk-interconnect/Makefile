LINUXINCLUDE := $(DEVCIE_MODULES_INCLUDE) $(LINUXINCLUDE)
# SPDX-License-Identifier: GPL-2.0

CFLAGS_core.o				:= -I$(if $(filter /%,$(src)),,$(srctree)/)$(src)
mtk-icc-core-objs			:= core.o

obj-$(CONFIG_INTERCONNECT_MTK_EXTENSION)	+= mtk-icc-core.o
