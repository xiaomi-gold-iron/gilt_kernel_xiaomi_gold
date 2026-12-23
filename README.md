<div align="center">

# Gilt Kernel

### Performance • Stability • Control

**A GKI-compliant Linux 6.6 custom kernel for Xiaomi Redmi Note 13 5G / 13R Pro / POCO X6 Neo (`gold` / `iron`).**

[![BakaSU](https://img.shields.io/badge/BakaSU-Multi--Manager-green)](https://github.com/Baka-SU/BakaSU)
[![SUSFS](https://img.shields.io/badge/SUSFS-gki--android15--6.6-orange)](https://gitlab.com/simonpunk/susfs4ksu)
[![Linux 6.6](https://img.shields.io/badge/Kernel-Linux%206.6-blue)](#-kernel-information)
[![MediaTek MT6833](https://img.shields.io/badge/Platform-MediaTek%20MT6833-purple)](#-supported-devices)
[![License](https://img.shields.io/badge/License-GPL%20v2-green)](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html)
[![GitHub Build](https://img.shields.io/github/actions/workflow/status/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/build.yml?branch=main)](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/actions/workflows/build.yml)

</div>

## Contents

- [About Gilt](#-about-gilt)
- [Why Gilt Kernel?](#-why-gilt-kernel)
- [Supported Devices](#-supported-devices)
- [Features](#-features)
- [Installation](#-installation)
- [Building from Source](#-building-from-source)
- [Troubleshooting](#-troubleshooting)
- [Kernel Information](#-kernel-information)
- [Contributing](#-contributing)
- [Credits](#-credits)
- [Disclaimer](#-disclaimer)

> [!WARNING]
> ### Flash at your own risk
>
> Custom kernel flashing can result in bootloops, data loss, or a non-booting device.
> **Always keep a working copy of your current `boot.img` before modifying your device.**
>
> The maintainers are **not responsible** for bricked devices, damaged hardware, data loss, or any other issues caused by using this kernel. By flashing Gilt Kernel, **you accept responsibility for the modifications you make to your device**.

## About Gilt

Gilt Kernel is a Linux 6.6 (`android15-6.6`) GKI kernel built for Xiaomi's MT6833 (Dimensity 6080) lineup, balancing **responsiveness, battery efficiency, root/hiding capabilities, and strict GKI KABI compatibility**.

Because it maintains `android/abi_gki_aarch64.stg` KMI parity (enforced automatically on every CI build), **only flashing `boot` is required** — stock and custom ROM vendor kernel modules (`vendor_boot` / `vendor_dlkm`) remain compatible without having to replace vendor partitions.

## Why Gilt Kernel?

Stock prebuilt GKI images keep conservative defaults and lack modern root, container, and tuning features. Gilt Kernel bridges that gap cleanly:

- **Boot-only GKI compatibility** — verified against `android/abi_gki_aarch64.stg` so vendor modules stay intact across Stock HyperOS and AOSP/LineageOS-based ROMs (Android 14–17).
- **Root & hiding built in** — [BakaSU](https://github.com/Baka-SU/BakaSU) with multi-manager support (`BakaSU`, `KernelSU-Next`, `KernelSU`, `KowSU`), [SUSFS](https://gitlab.com/simonpunk/susfs4ksu), [NoMount](https://github.com/maxsteeel/nomount), and [Baseband-Guard](https://github.com/vc-teahouse/Baseband-guard).
- **Curated KABI-safe performance** — CASS capacity-aware scheduler, ADIOS default I/O scheduler, arm64 vDSO `getrandom()`, MGLRU forced on, DAMON proactive reclaim & LRU sorting, THP/compaction/vmscan/filemap upstream backports, F2FS/JBD2 tuning, and power-efficient workqueues.
- **Modern networking & containers** — BBRv3 default TCP congestion control, FQ-PIE/PIE/CAKE qdiscs, IPSet, IPv6 NAT, TTL target, NTSync, USB Arsenal gadget HID support, and DroidSpaces-OSS container support out of the box.

## Supported Devices

| Device | Codename / Variants | Status |
|---|---|---|
| Redmi Note 13 5G | `gold`, `gold_in`, `gold_cn` | Supported |
| Redmi Note 13R Pro | `gold`, `gold_cn` | Supported |
| POCO X6 Neo | `iron`, `iron_gl` | Supported |

> **Important:** The same AnyKernel3 image boots all variants listed above (`gold` / `iron` MT6833 family, Android 14–17). Do **not** flash it on unrelated MediaTek or Snapdragon devices.

### Feature Matrix

| Feature | Status |
|---|:---:|
| **Root & Security** | |
| BakaSU (Multi-Manager: BakaSU / KSUN / KSU / KowSU) | ✅ |
| SUSFS (`gki-android15-6.6`) | ✅ |
| NoMount | ✅ |
| Baseband-Guard | ✅ |
| Clang CFI & Shadow Call Stack | ✅ |
| **Performance & I/O** | |
| CASS Scheduler (CFS + RT + min_freq scale) | ✅ |
| ADIOS I/O Scheduler (default) | ✅ |
| arm64 vDSO `getrandom()` (6.12 backport) | ✅ |
| MGLRU (forced fully enabled) | ✅ |
| Workqueue Power-Efficient Mode (default) | ✅ |
| F2FS / JBD2 / EXT4 / VFS Tuning & Fixes | ✅ |
| PM Freezer (1s) / Wakeup / Alarmtimer Tuning | ✅ |
| Upstream MM & Net Backports (vmscan, vmalloc, filemap, THP, compaction, bridge/ipset/cake) | ✅ |
| **Memory** | |
| ZRAM LZ4 default + Writeback + Multi-Comp + Memory Tracking | ✅ |
| DAMON (`VADDR`, `PADDR`, `SYSFS`, `RECLAIM`, `LRU_SORT`) | ✅ |
| EROFS (`PCPU_KTHREAD` + `PCPU_KTHREAD_HIPRI`) | ✅ |
| TMPFS XATTR & POSIX ACL | ✅ |
| **Networking** | |
| BBRv3 (default) & BBR / CUBIC | ✅ |
| FQ-PIE (default), PIE, CAKE, FQ-CoDel | ✅ |
| IPSet, IPv6 NAT, Masquerade & TTL/HL Target | ✅ |
| Socket Buffer Scaling (`_SK_MEM_PACKETS` 1024) | ✅ |
| **Advanced** | |
| DroidSpaces-OSS Container Support | ✅ |
| USB Arsenal (`CONFIGFS_F_HID`) | ✅ |
| NTSync (`/dev/ntsync`) | ✅ |

## Features

### Root & Security

- [**BakaSU**](https://github.com/Baka-SU/BakaSU) — KernelSU-based root solution with **Multi-Manager Support** (`BakaSU`, `KernelSU-Next`, `KernelSU`, and `KowSU`).
- [**SUSFS**](https://gitlab.com/simonpunk/susfs4ksu) — kernel-side root and mount hiding on the `gki-android15-6.6` branch.
- [**NoMount**](https://github.com/maxsteeel/nomount) — kernel VFS path redirection support without polluting mount tables.
- [**Baseband-Guard**](https://github.com/vc-teahouse/Baseband-guard) — LSM protection guarding critical partitions from unauthorized writes while keeping kernel/recovery flashing functional.
- **Hardening** — Clang Control Flow Integrity (`CONFIG_CFI_CLANG`), Shadow Call Stack (`CONFIG_SHADOW_CALL_STACK`), and `CONFIG_MODVERSIONS` enabled.

### Performance & I/O

- **CASS Scheduler** — Capacity Aware Superset Scheduler (`CONFIG_SCHED_CASS`) for both CFS and RT tasks with `arch_scale_min_freq_capacity()` support, `!SIS_UTIL` scan-update bypass, and `CACHE_HOT_BUDDY` disabled for MT6833's DynamIQ Shared Unit.
- **ADIOS I/O Scheduler [DEFAULT]** — Adaptive Deadline I/O Scheduler with latency modeling set as the default blk-mq scheduler (`CONFIG_MQ_IOSCHED_DEFAULT_ADIOS`).
- **arm64 vDSO `getrandom()`** — backported Linux 6.12 `__kernel_getrandom` userspace fast path (`CONFIG_VDSO_GETRANDOM`) using ChaCha20 fast-key-erasure.
- **Storage & Filesystem Tuning** — JBD2 max commit age raised to 30s and lockless `jbd2_transaction_committed()` backport; F2FS I/O timeout tuned to 6ms, urgent GC sleep to 50ms, `DEF_MIN_FSYNC_BLOCKS` to 20, and `f2fs_merge_page_bio()` UAF fix; ext4 fast-commit/DAX/xattr upstream fixes; VFS cache pressure lowered to 50.
- **Power & Sleep Tuning** — `WQ_POWER_EFFICIENT_DEFAULT=y`, 1s Android PM freezer timeout, reduced redundant `s2idle_wake()` calls, and tighter alarmtimer wakeup holdoff windows.
- **Memory Management** — MGLRU capabilities forced on by default, memcg-scoped MGLRU proactive reclaim accounting, `kswapd` `cache_trim_mode` retry on failure, concurrent mmap readahead fix, fewer xarray lookups in `filemap_get_read_batch()`, THP scan/collapse/TLB-batch improvements, proactive compaction watermark tuning, costly-order socket pressure filtering, `vmalloc` ptdump lock fix, and `page_reporting` freezable workqueue fix.

### Memory

- **ZRAM** — LZ4 default compression (`CONFIG_ZRAM_DEF_COMP_LZ4`) with multi-compression streams, writeback, CMA recompression allocation, and block memory tracking (`CONFIG_ZRAM_MEMORY_TRACKING`), kept modular (`CONFIG_ZRAM=m`) for stock module compatibility.
- **DAMON** — virtual and physical address monitoring, sysfs interface, DAMON reclaim, and LRU sorting enabled.
- **EROFS & TMPFS** — EROFS high-priority per-CPU decompression kthreads (`CONFIG_EROFS_FS_PCPU_KTHREAD_HIPRI`), plus `TMPFS_XATTR` and `TMPFS_POSIX_ACL`.

### Networking

- **BBRv3 [DEFAULT]** — BBRv3 TCP congestion control set as default (`CONFIG_DEFAULT_TCP_CONG="bbr"`).
- **Queue Disciplines** — FQ-PIE set as default (`CONFIG_DEFAULT_FQ_PIE`), with PIE, CAKE, FQ, and FQ-CoDel available.
- **Packet Filtering & Tuning** — Full IPSet family, IPv6 NAT/Masquerade, IPv4 TTL & IPv6 HL targets, and `_SK_MEM_PACKETS` increased from 256 to 1024.

### Advanced

- [**DroidSpaces-OSS**](https://github.com/ravindu644/Droidspaces-OSS) — container-ready namespaces (`USER_NS`, `IPC_NS`, `SYSVIPC`, `POSIX_MQUEUE`, `MACVLAN`, `ANDROID_BINDERFS`).
- [**USB Arsenal**](https://github.com/ravindu644/USB-Arsenal) — ConfigFS USB HID, UAC2, MIDI, and UVC gadget support.
- **NTSync** — Windows NT synchronization primitive driver (`/dev/ntsync`) for Wine/Proton workloads.

## Installation

### Prerequisites

- **Unlocked bootloader**
- **Backup of your current `boot.img`** (from stock HyperOS or your current custom ROM)
- A supported KernelSU-compatible manager app (`BakaSU` / `KernelSU-Next` / `KernelSU` / `KowSU`)

### Method 1 — Custom Recovery (`adb sideload` / ZIP flash)

1. Download the `*-AnyKernel3.zip` archive from the [GitHub Actions](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/actions/workflows/build.yml) run artifacts or [Releases](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/releases).
2. Clean up any incompatible previous root setup (e.g. uninstall Magisk or restore clean `boot.img` if switching from LKM).
3. Flash via custom recovery (`adb sideload <kernel>-AnyKernel3.zip` or Install ZIP).
4. Install your preferred supported KernelSU manager app and reboot.

### Method 2 — Root Manager / Kernel Flasher

If already rooted with BakaSU/KernelSU or using a Kernel Flasher app, flash the `*-AnyKernel3.zip` directly to the active slot and reboot.

### Method 3 — Manual Boot Image Patching (`magiskboot`)

```bash
# 1. Unpack your current boot.img
magiskboot unpack boot.img

# 2. Extract Image.gz (or rename/decompress Image.gz from the AnyKernel3 zip to kernel)
cp Image.gz kernel

# 3. Repack boot.img
magiskboot repack boot.img

# 4. Flash the repacked boot image
fastboot flash boot new-boot.img
```

## Building from Source

```bash
# 1. Clone the repository with its submodules (BakaSU, Baseband-guard, NoMount, susfs4ksu)
git clone --recurse-submodules https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold.git
cd gilt_kernel_xiaomi_gold

# 2. Set up the LLVM/Clang build environment
export ARCH=arm64
export LLVM=1
export LLVM_IAS=1
export CROSS_COMPILE=aarch64-linux-gnu-

# 3. Generate defconfig and build Image.gz + modules
make O=out gilt_defconfig LOCALVERSION=""
make O=out -j"$(nproc)" LOCALVERSION="" Image.gz modules
```

Output image is generated at `out/arch/arm64/boot/Image.gz`. Every push and workflow dispatch on GitHub Actions also validates Kconfig assertions and checks all exported symbols in `out/Module.symvers` against `android/abi_gki_aarch64.stg`.

## Troubleshooting

| Issue | Solution |
|---|---|
| **Bootloop after flashing** | Boot to recovery or fastboot and restore your backed-up `boot.img`: `fastboot flash boot boot.img` |
| **Root not detected** | Ensure you are using a supported manager (`BakaSU`, `KernelSU-Next`, `KernelSU`, or `KowSU`) and reboot |
| **Recovery ADB sideload errors** | Use the latest AnyKernel3 ZIP from CI; it ships a static `arm64` busybox with hardlink fallback |
| **Module fails to mount** | Ensure your NoMount / SUSFS modules are up to date for GKI 6.6 |

## Kernel Information

| Property | Value |
|---|---|
| **Devices** | Redmi Note 13 5G / 13R Pro / POCO X6 Neo |
| **Codenames** | `gold`, `iron`, `gold_in`, `gold_cn`, `iron_gl` |
| **Base Kernel** | Linux 6.6 (`android15-6.6`) |
| **Defconfig** | `gilt_defconfig` |
| **Localversion** | `-android15-8-gilt` |
| **Architecture** | `arm64` (GKI + `android/abi_gki_aarch64.stg`) |

## Contributing

Contributions are welcome via GitHub issues and pull requests:
- Keep commits small, single-topic, and clean so changes stay easy to forward-port to newer GKI branches.
- Ensure CI builds pass both `Verify Kernel` Kconfig checks and the zero-drift `android/abi_gki_aarch64.stg` KABI gate.

## Credits

- **KernelSU / Multi-Manager** — [tiann](https://github.com/tiann/KernelSU), [Baka-SU](https://github.com/Baka-SU/BakaSU), [WildKernels](https://github.com/WildKernels/GKI_KernelSU_SUSFS)
- **SUSFS** — [simonpunk](https://gitlab.com/simonpunk/susfs4ksu)
- **NoMount** — [maxsteeel](https://github.com/maxsteeel/nomount)
- **Baseband-Guard** — [vc-teahouse](https://github.com/vc-teahouse/Baseband-guard)
- **ADIOS I/O Scheduler** — Masahito Suzuki (firelzrd)
- **Sultan Kernels** — [kerneltoast](https://github.com/kerneltoast)
- **Origin-Kernel** — [zer0static / samakshkambxj](https://github.com/zer0static/Origin-Kernel) for optimization and README inspiration
- **AnyKernel3** — [osm0sis](https://github.com/osm0sis/AnyKernel3)
- **DroidSpaces-OSS & USB Arsenal** — [ravindu644](https://github.com/ravindu644)

## Disclaimer

Flashing a custom kernel carries inherent risks, including bootloops or data loss. Always keep a backup of your stock or working `boot.img` before flashing.

**Proceed at your own risk.**
