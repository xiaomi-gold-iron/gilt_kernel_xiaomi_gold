<div align="center">

# 🔥 Gilt Kernel

### Performance • Stealth • Stability • Control

**A feature-rich custom kernel for Redmi Note 13 5G / 13R Pro 5G / POCO X6 Neo 5G (`gold` / `iron`).**

[![BakaSU](https://img.shields.io/badge/BakaSU-Multi--Manager-green)](https://github.com/Baka-SU/BakaSU)
[![SUSFS](https://img.shields.io/badge/SUSFS-android17--6.18-orange)](https://gitlab.com/simonpunk/susfs4ksu)
[![NoMount](https://img.shields.io/badge/NoMount-Integrated-blueviolet)](https://github.com/maxsteeel/nomount)
[![Linux 6.18](https://img.shields.io/badge/Kernel-Linux%206.18-blue)](#-kernel-information)
[![MediaTek MT6833](https://img.shields.io/badge/Platform-MediaTek%20MT6833-purple)](#-supported-devices)
[![License](https://img.shields.io/badge/License-GPL%20v2-green)](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html)
[![GitHub release](https://img.shields.io/github/v/release/xiaomi-gold-iron/gilt_kernel_xiaomi_gold)](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/releases)

</div>

<p align="center">
  <img src="./main.png?v=2" height="400" alt="Gilt Kernel" />
</p>

## 📚 Contents

- [About Gilt](#-about-gilt)
- [Why Gilt Kernel?](#-why-gilt-kernel)
- [Supported Devices](#-supported-devices)
- [Recently Landed](#-recently-landed)
- [Installation](#-installation)
- [Building from Source](#-building-from-source)
- [Troubleshooting](#-troubleshooting)
- [Kernel Information](#-kernel-information)
- [Useful Links](#-useful-links)
- [Contributing](#-contributing)
- [Credits](#-credits)
- [Disclaimer](#-disclaimer)

> [!WARNING]
> ### ⚠️ Flash at your own risk
>
> Custom kernel flashing can result in bootloops, data loss, or a non-booting device.
> **Always keep a working copy of your stock/current `boot.img` before modifying your device.**
>
> The maintainer is **not responsible** for bricked devices, damaged hardware, data loss, or any other issues caused by using this kernel. By flashing Gilt Kernel, **you accept responsibility for the modifications you make to your device**.

## 🚀 About Gilt

Gilt Kernel is built with a focus on balancing **performance, stability, battery life, and additional kernel functionality** for MediaTek MT6833 (Dimensity 6080) Xiaomi devices (`gold` / `iron`).

The project combines kernel features, upstream Linux backports, scheduler and memory tuning, and selected third-party components into a single **GKI KABI-compliant `boot` image** that works without replacing `vendor_boot` or vendor kernel modules.

## 💡 Why Gilt Kernel?

Stock prebuilt MediaTek GKI kernels keep conservative defaults and lack features power users expect. Gilt Kernel fills that gap:

- **Root done right** — BakaSU with Multi-Manager support (`BakaSU`, `KernelSU-Next`, `KernelSU`, `KowSU`), SUSFS, NoMount, and Baseband-Guard for seamless root and hiding.
- **Performance without compromise** — CASS capacity-aware scheduling (CFS + RT), ADIOS default I/O scheduler, arm64 vDSO `getrandom()`, and curated optimization patches improve responsiveness without hurting battery life.
- **Modern networking** — BBRv3 as default, FQ-PIE/PIE/CAKE qdiscs, IPSet, IPv6 NAT, and TTL manipulation out of the box.
- **Boot + Vendor Modules GKI compatibility** — verified against `gki/aarch64/abi.stg` on every CI build, with AnyKernel3 flashing `boot`, injecting matching `vendor_boot` modules/DTB on-device, and updating `vendor_dlkm` and `dtbo`.
- **Transparent development** — open source, clean single-topic commits for easy forward-porting, with upstream backports for stability and security.

## 📱 Supported Devices

| Device | Codename | Status |
|---|---|---|
| Redmi Note 13 5G | `gold`, `gold_in`, `gold_cn` | 🟢 Supported |
| Redmi Note 13R Pro 5G | `gold`, `gold_cn` | 🟢 Supported |
| POCO X6 Neo 5G | `iron`, `iron_gl` | 🟢 Supported |

> **Important:** The same kernel image boots all `gold` / `iron` variants listed above. It is still built for this MT6833 family only — do not flash it on any other Xiaomi or Redmi device.

### 🔐 Root & Security

- [**BakaSU**](https://github.com/Baka-SU/BakaSU) — KernelSU-based root solution operating in kernel mode with **Multi-Manager Support**, working with `BakaSU`, [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next), [KernelSU](https://github.com/tiann/KernelSU), and [KowSU](https://github.com/deepongi-labs/KernelSU-KoWSU).
- [**SUSFS**](https://gitlab.com/simonpunk/susfs4ksu) — kernel-side hiding adapted for Android 17 (`Linux 6.18`): suspicious paths and mounts, kstat spoofing, open redirect, suspicious maps, uname/cmdline spoofing, and AVC/symbol hiding.
- [**NoMount**](https://github.com/maxsteeel/nomount) — VFS path redirection and virtual file injection without polluting mount tables, coexisting with SUSFS and Linux 6.18 `mnt_idmap`.
- [**Baseband-Guard**](https://github.com/vc-teahouse/Baseband-guard) — LSM-based protection that blocks unauthorized writes to critical partitions and device nodes while keeping boot/recovery flashing working.

### ⚡ Performance

- **CASS (Capacity Aware Superset Scheduler)** — capacity-aware runqueue selection for both CFS and RT tasks with `arch_scale_min_freq_capacity()` frequency-floor awareness, `!SIS_UTIL` scan-update bypass, and `CACHE_HOT_BUDDY` disabled for MT6833's DynamIQ Shared Unit.
- **ADIOS I/O scheduler** — Adaptive Deadline I/O Scheduler with learning-based latency modeling, set as the default multi-queue scheduler (`CONFIG_MQ_IOSCHED_DEFAULT_ADIOS`).
- **arm64 vDSO `getrandom()`** — native Linux 6.18 userspace ChaCha20 fast-key-erasure RNG (`__kernel_getrandom`) eliminating syscall overhead once the kernel CRNG is ready.
- **Boeffla Generic Wakelock Blocker** — `/sys/class/misc/boeffla_wakelock_blocker/` interface allowing userspace kernel managers to selectively suppress noisy wakeup sources without breaking GKI KABI.
- **Optimization patches** — curated memory, I/O, filesystem, PM, and networking tuning from Android and upstream Linux.

### 🧠 Memory

- **ZRAM with LZ4 compression** — built-in (`CONFIG_ZRAM=y`, `CONFIG_ZSMALLOC=y`) with LZ4 default (`CONFIG_ZRAM_DEF_COMP_LZ4`), multi-compression streams, writeback, CMA recompression allocation, and block memory tracking.
- **TMPFS_XATTR & TMPFS_POSIX_ACL** — extended attributes and POSIX ACLs for tmpfs.
- **DAMON** — virtual and physical address monitoring (`DAMON_VADDR`, `DAMON_PADDR`), sysfs interface, DAMON reclaim, and LRU sorting for proactive memory management.
- **MGLRU & MM Backports** — MGLRU caps forced on by default, memcg-scoped proactive reclaim stats, kswapd `cache_trim_mode` retry on failure, concurrent mmap readahead fix, fewer xarray lookups in `filemap_get_read_batch()`, THP scan/collapse/TLB-batch improvements, proactive compaction watermark tuning, and costly-order socket pressure filtering.

### 🌐 Networking

- **BBRv3 [DEFAULT]** — modern TCP congestion control for high throughput and low latency (`CONFIG_DEFAULT_TCP_CONG="bbr"`).
- **FQ-PIE [DEFAULT], PIE & CAKE** — queue disciplines for bufferbloat control.
- **IPSet & IPv6 NAT** — full IPSet family, IPv6 NAT, and Masquerade support.
- **TTL Target** — IPv4 TTL and IPv6 Hop Limit manipulation (`IP_NF_TARGET_TTL`, `IP6_NF_TARGET_HL`).
- **Socket tuning** — `_SK_MEM_PACKETS` increased from 256 to 1024.

### 🐧 Advanced

- [**DroidSpaces-OSS**](https://github.com/ravindu644/Droidspaces-OSS) — container support backed by `USER_NS`, `SYSVIPC`, `POSIX_MQUEUE`, `IPC_NS`, `MACVLAN`, and `ANDROID_BINDERFS`.
- [**USB Arsenal**](https://github.com/ravindu644/USB-Arsenal) — ConfigFS USB gadget HID, UAC2, MIDI, and UVC support.
- **NTSync** — native Linux 6.18 Windows NT synchronization primitives (`/dev/ntsync`).

## ✅ Recently Landed

- ✅ **Android 17 / Linux 6.18.70 Upstream** — rebased onto AOSP `android17-6.18-lts` (`Linux 6.18.70`) with full MT6833/`gold` vendor driver adaptation for 6.18 APIs.
- ✅ **Boeffla Wakelock Blocker** — added KABI-safe generic wakelock blocker (`CONFIG_BOEFFLA_WL_BLOCKER=y`).
- ✅ **NoMount VFS Redirection** — integrated self-contained NoMount (`CONFIG_NOMOUNT=y`), coexisting cleanly with SUSFS on 6.18.
- ✅ **CASS CPU Scheduler** — Capacity Aware Superset Scheduler for CFS + RT with `arch_scale_min_freq_capacity()` and DynamIQ `CACHE_HOT_BUDDY` tuning.
- ✅ **ADIOS I/O Scheduler** — Adaptive Deadline I/O scheduler adapted for Linux 6.18 blk-mq and set as default.
- ✅ **WQ Power Efficiency** — `CONFIG_WQ_POWER_EFFICIENT_DEFAULT=y` plus PM freezer (1s), s2idle wakeup, and alarmtimer holdoff optimizations.
- ✅ **ZRAM & DAMON** — built-in ZRAM/zsmalloc with LZ4 default, CMA recompression allocation, memory tracking, and DAMON reclaim + LRU sorting.

**Backported Upstream Fixes:**

- **f2fs & ext4** — F2FS `f2fs_merge_page_bio()` UAF fix, urgent GC 50ms sleep, 6ms IO timeout, 20 `min_fsync_blocks`; ext4 fast-commit error propagation, disable DAX on encrypted files, xattr space/cache fixes; JBD2 30s commit age & lockless `jbd2_transaction_committed()`.
- **mm** — `vmalloc` init_mm lock for ptdump UAF, `page_reporting` freezable workqueue, `percpu-km` bitmap fix, MGLRU/vmscan/filemap/khugepaged/THP/compaction/vmpressure backports.
- **Network, USB & cgroup** — bridge multicast master VLAN UAF, IP fragment GSO strip, `cls_u32` hash skip, `sch_cake` spurious `WARN_ON` drop, `ipset` `list:set` refcount race, USB `f_ncm` unbind double-free, and `cpuset` DL migration reset fix.

## 📲 Installation

### Prerequisites

- **Unlocked bootloader**
- **Backup of your current `boot.img`**
- A supported KernelSU-compatible manager app (`BakaSU` / `KernelSU-Next` / `KernelSU` / `KowSU`)

### Method 1 — Custom Recovery (`adb sideload` / ZIP flash)

1. Download the `*-AnyKernel3.zip` archive from [GitHub Actions](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/actions/workflows/build.yml) or [Releases](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/releases).
2. Clean up any conflicting previous root setup:
   - **Magisk:** fully uninstall before flashing.
   - **KSU LKM:** restore your stock `boot.img` before switching.
3. Boot to recovery and flash via `adb sideload <kernel>-AnyKernel3.zip` (or Install ZIP).
4. Install your preferred supported KernelSU manager app and reboot.

### Method 2 — KernelSU / Kernel Flasher App

If already rooted with BakaSU, KernelSU, or a compatible fork, flash the **AnyKernel3 ZIP directly from the manager** or the Kernel Flasher app and reboot.

### Method 3 — Manual Boot Image Patching

```bash
# Unpack current boot image
./magiskboot unpack boot.img

# Extract Image.gz from the AnyKernel3 zip and replace kernel
cp Image.gz kernel

# Repack
./magiskboot repack boot.img

# Flash the patched image
fastboot flash boot new-boot.img
```

## 🔧 Building from Source

```bash
# Clone the repository with its submodules
git clone --recurse-submodules https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold.git
cd gilt_kernel_xiaomi_gold

# Set up the build environment (clang/LLVM with the integrated assembler)
export ARCH=arm64
export LLVM=1
export LLVM_IAS=1
export CROSS_COMPILE=aarch64-linux-gnu-

# Generate defconfig
make O=out gilt_defconfig LOCALVERSION=""

# Build the kernel and modules
make O=out -j"$(nproc)" LOCALVERSION="" Image.gz modules
```

Output kernel image will be at `out/arch/arm64/boot/Image.gz`. Submodules (`BakaSU`, `Baseband-guard`, `NoMount`, `susfs4ksu`) must be initialized, so run `git submodule update --init --recursive` if you cloned without `--recurse-submodules`.

### 🤖 Continuous Integration

The workflow in [build.yml](.github/workflows/build.yml) builds `gilt_defconfig` with LLVM/Clang + Rust + `ccache`, verifies required Kconfig symbols, enforces zero CRC drift across exported symbols against `gki/aarch64/abi.stg`, builds all MT6833/`gold` vendor modules and DTBs, and packages `*-AnyKernel3.zip`, `boot.img`, `dtbo.img`, `vendor_dlkm.img`, and `gilt-6.18-vendor-modules` (with an optional `publish_release` toggle to publish to the `latest` GitHub Release). For inline ROM source builds, use `gold_defconfig`.

## 🔍 Troubleshooting

| Issue | Solution |
|---|---|
| **Bootloop after flashing** | Boot to recovery or fastboot and restore your backed-up `boot.img`: `fastboot flash boot boot.img` |
| **No root access** | Install a supported manager (`BakaSU`, `KernelSU-Next`, `KernelSU`, or `KowSU`) and reboot |
| **App detects root (Play Integrity)** | Enable DenyList / SUSFS hiding features in your manager and SUSFS module |
| **Modules do not mount via NoMount** | Ensure you have a compatible NoMount userspace module installed |
| **Wi-Fi / BT broken** | Restore your ROM's matching `boot.img` and re-flash only the AnyKernel3 zip; do not flash mismatched `vendor_boot` images |

If none of these work, collect logs (`dmesg`, `logcat`) and open an issue on GitHub.

## 🛠️ Kernel Information

| Codename | Device | Kernel | Root Method |
|---|---|---|---|
| `gold` | Redmi Note 13 5G / 13R Pro 5G | 6.18.70 | BakaSU (Multi-Manager) |
| `iron` | POCO X6 Neo | 6.18.70 | BakaSU (Multi-Manager) |

Both codenames share the same image, built from `android17-6.18-lts` (`CONFIG_LOCALVERSION="-android17-gilt"`).

## 🔗 Useful Links

- [GitHub Actions Builds](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/actions/workflows/build.yml)
- [GitHub Releases](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/releases)
- [AnyKernel3 — osm0sis](https://github.com/osm0sis/AnyKernel3)

## 🤝 Contributing

Contributions are welcome. Here's how you can help:

- **Bug reports** — open an issue with device model, OS version, logs, and steps to reproduce.
- **Code contributions** — fork the repo, keep commits small and single-topic so they forward-port cleanly to newer GKI trees, and submit a pull request.
- **Verification** — ensure required Kconfig checks and the `gki/aarch64/abi.stg` KABI gate pass with zero drifted symbols.

## 🙏 Credits

- **Initial bringup of in-tree kernel modules** — [Star-caorui](https://github.com/Star-caorui)
- **KernelSU** — [tiann](https://github.com/tiann/KernelSU)
- **BakaSU** — [Baka-SU](https://github.com/Baka-SU/BakaSU)
- **Multi-Manager Reference** — [WildKernels](https://github.com/WildKernels/GKI_KernelSU_SUSFS)
- **SUSFS** — [simonpunk](https://gitlab.com/simonpunk/susfs4ksu)
- **Sultan Kernels (CASS & PM tuning)** — [kerneltoast](https://github.com/kerneltoast)
- **NoMount** — [maxsteeel](https://github.com/maxsteeel/nomount)
- **ADIOS I/O Scheduler** — Masahito Suzuki (firelzrd)
- **Boeffla Wakelock Blocker** — andip71
- **Baseband-Guard** — [vc-teahouse](https://github.com/vc-teahouse/Baseband-guard)
- **DroidSpaces-OSS & USB Arsenal** — [ravindu644](https://github.com/ravindu644)
- **AnyKernel3** — [osm0sis](https://github.com/osm0sis/AnyKernel3)
- **Origin-Kernel (optimizations & README inspiration)** — [zer0static](https://github.com/zer0static/Origin-Kernel)

Thanks to all contributors, testers, and the Redmi Note 13 5G / 13R Pro 5G / POCO X6 Neo 5G community.

## ⭐ Like My Work?

If you found **Gilt Kernel** useful, consider giving the repo a **star** on GitHub — it helps support the project!

## ⚠️ Disclaimer

Flashing a custom kernel involves inherent risks, including bootloops, data loss, or device failure. Unlocking the bootloader or modifying system software may also affect warranty or service eligibility.

Always back up your data and stock `boot.img` before flashing. Supported `gold` / `iron` codenames share the same image, so do not flash it on any other device.

**Proceed at your own risk.**
