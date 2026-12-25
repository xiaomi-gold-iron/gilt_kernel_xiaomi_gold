LINUXINCLUDE := $(DEVCIE_MODULES_INCLUDE) $(LINUXINCLUDE)
ccflags-y += -I$(srctree)
ccflags-y += -I$(if $(filter /%,$(src)),,$(srctree)/)$(src)	# for the trace events

obj-$(CONFIG_BINDER_PRIO) += binder_prio.o
