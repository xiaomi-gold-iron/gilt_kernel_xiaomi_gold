<div align="center">

# 🔥 Gilt Kernel

### Performance • Stability • Control

**A feature-rich, KABI-safe GKI custom kernel for Redmi Note 13 5G / 13R Pro / POCO X6 Neo (`gold` / `iron`).**

[![BakaSU](https://img.shields.io/badge/BakaSU-Multi--Manager-green)](https://github.com/Baka-SU/BakaSU)
[![SUSFS](https://img.shields.io/badge/SUSFS-gki--android15--6.6-orange)](https://gitlab.com/simonpunk/susfs4ksu)
[![ZeroMount](https://img.shields.io/badge/ZeroMount-Integrated-blueviolet)](https://github.com/Enginex0/zeromount)
[![Linux 6.6](https://img.shields.io/badge/Kernel-Linux%206.6-blue)](#-kernel-information)
[![MediaTek MT6833](https://img.shields.io/badge/Platform-MediaTek%20MT6833-purple)](#-supported-devices)
[![License](https://img.shields.io/badge/License-GPL%20v2-green)](https://www.gnu.org/licenses/old-licenses/gpl-2.0.html)
[![GitHub release](https://img.shields.io/github/v/release/xiaomi-gold-iron/gilt_kernel_xiaomi_gold)](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/releases)

</div>

<p align="center">
  <img src="./main.png" height="400" alt="Gilt Kernel" />
</p>

## 📚 Contents

- [About Gilt](#-about-gilt)
- [Why Gilt Kernel?](#-why-gilt-kernel)
- [Supported Devices](#-supported-devices)
- [Feature Availability Matrix](#-feature-availability-matrix)
- [Features](#-features)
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

## 🌌 About Gilt

Gilt Kernel is built with a focus on balancing **performance, stability, battery life, and additional kernel functionality** for MediaTek MT6833 (Dimensity 6080) Xiaomi devices (`gold` / `iron`).

The project combines kernel features, upstream Linux backports, scheduler and memory tuning, and selected third-party components into a single **GKI KABI-compliant `boot` image** that works without replacing `vendor_boot` or vendor kernel modules.

## 💡 Why Gilt Kernel?

Stock prebuilt MediaTek GKI kernels keep conservative defaults and lack features power users expect. Gilt Kernel fills that gap:

- **Root done right** — BakaSU with Multi-Manager support (`BakaSU`, `KernelSU-Next`, `KernelSU`, `KowSU`), SUSFS, ZeroMount, and Baseband-Guard for seamless root and hiding.
- **Performance without compromise** — CASS capacity-aware scheduling (CFS + RT), ADIOS default I/O scheduler, arm64 vDSO `getrandom()`, and curated optimization patches improve responsiveness without hurting battery life.
- **Modern networking** — BBRv3 as default, FQ-PIE/PIE/CAKE qdiscs, IPSet, IPv6 NAT, and TTL manipulation out of the box.
- **Boot-only GKI compatibility** — verified against `android/abi_gki_aarch64.stg` on every CI build, so one AnyKernel3 package flashes cleanly onto `boot` across Stock HyperOS and AOSP/LineageOS ROMs (Android 14–17).
- **Transparent development** — open source, clean single-topic commits for easy forward-porting, with upstream backports for stability and security.

## 📱 Supported Devices

| Device | Codename | Status |
|---|---|---|
| Redmi Note 13 5G | `gold`, `gold_in`, `gold_cn` | 🟢 Supported |
| Redmi Note 13R Pro | `gold`, `gold_cn` | 🟢 Supported |
| POCO X6 Neo | `iron`, `iron_gl` | 🟢 Supported |

> **Important:** The same kernel image boots all `gold` / `iron` variants listed above. It is still built for this MT6833 family only — do not flash it on any other Xiaomi or Redmi device.

### 🧩 Feature Availability Matrix

Release notes take priority over this table — availability may change between builds.

| Feature | `gold` (Note 13 5G / 13R Pro) | `iron` (POCO X6 Neo) |
|---|:---:|:---:|
| **Root & Security** | | |
| BakaSU | ✅ | ✅ |
| Multi-manager KSU (`BakaSU` / `KSUN` / `KSU` / `KowSU`) | ✅ | ✅ |
| SUSFS (`gki-android15-6.6`) | ✅ | ✅ |
| ZeroMount | ✅ | ✅ |
| Baseband-Guard | ✅ | ✅ |
| **Performance** | | |
| CASS Scheduler (CFS + RT) | ✅ | ✅ |
| ADIOS I/O Scheduler (default) | ✅ | ✅ |
| arm64 vDSO `getrandom()` | ✅ | ✅ |
| Optimization patches | ✅ | ✅ |
| **Memory** | | |
| ZRAM LZ4 (default) | ✅ | ✅ |
| ZRAM Writeback & Memory Tracking | ✅ | ✅ |
| TMPFS_XATTR & TMPFS_POSIX_ACL | ✅ | ✅ |
| DAMON (`VADDR`, `PADDR`, `RECLAIM`, `LRU_SORT`) | ✅ | ✅ |
| **Networking** | | |
| BBRv3 (default) | ✅ | ✅ |
| FQ-PIE (default), PIE & CAKE | ✅ | ✅ |
| IPSet & IPv6 NAT | ✅ | ✅ |
| TTL Target | ✅ | ✅ |
| **Advanced** | | |
| DroidSpaces-OSS | ✅ | ✅ |
| USB Arsenal (`CONFIGFS_F_HID`) | ✅ | ✅ |
| NTSync | ✅ | ✅ |

**Legend:** ✅ Available · 🚧 WIP · ❌ Unavailable

## ✨ Features

### 🔐 Root & Security

- [**BakaSU**](https://github.com/Baka-SU/BakaSU) — KernelSU-based root solution operating in kernel mode with **Multi-Manager Support**, working with `BakaSU`, [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next), [KernelSU](https://github.com/tiann/KernelSU), and [KowSU](https://github.com/deepongi-labs/KernelSU-KoWSU).
- [**SUSFS**](https://gitlab.com/simonpunk/susfs4ksu) — kernel-side hiding using SUSFS (`gki-android15-6.6`): suspicious paths and mounts, kstat spoofing, open redirect, suspicious maps, uname/cmdline spoofing, and AVC/symbol hiding.
- [**ZeroMount**](https://github.com/Enginex0/zeromount) — VFS path redirection and virtual file injection without polluting mount tables, coexisting with SUSFS and Linux 6.6 `mnt_idmap`.
- [**Baseband-Guard**](https://github.com/vc-teahouse/Baseband-guard) — LSM-based protection that blocks unauthorized writes to critical partitions and device nodes while keeping boot/recovery flashing working.

### ⚡ Performance

- **CASS (Capacity Aware Superset Scheduler)** — capacity-aware runqueue selection for both CFS and RT tasks with `arch_scale_min_freq_capacity()` frequency-floor awareness, `!SIS_UTIL` scan-update bypass, and `CACHE_HOT_BUDDY` disabled for MT6833's DynamIQ Shared Unit.
- **ADIOS I/O scheduler** — Adaptive Deadline I/O Scheduler with learning-based latency modeling, set as the default multi-queue scheduler (`CONFIG_MQ_IOSCHED_DEFAULT_ADIOS`).
- **arm64 vDSO `getrandom()`** — backported Linux 6.12 userspace ChaCha20 fast-key-erasure RNG (`__kernel_getrandom`) eliminating syscall overhead once the kernel CRNG is ready.
- **Optimization patches** — curated memory, I/O, filesystem, PM, and networking tuning from Android and upstream Linux.

### 🧠 Memory

- **ZRAM with LZ4 compression** — LZ4 default (`CONFIG_ZRAM_DEF_COMP_LZ4`), multi-compression streams, writeback, CMA recompression allocation, and block memory tracking, kept modular (`CONFIG_ZRAM=m`) for stock module compatibility.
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
- **NTSync** — Windows NT synchronization primitives (`/dev/ntsync`).

## ✅ Recently Landed

- ✅ **ZeroMount VFS Redirection** — replaced NoMount with ZeroMount (`CONFIG_ZEROMOUNT=y`), coexisting cleanly with SUSFS on 6.6.
- ✅ **CASS CPU Scheduler** — Capacity Aware Superset Scheduler for CFS + RT with `arch_scale_min_freq_capacity()` and DynamIQ `CACHE_HOT_BUDDY` tuning.
- ✅ **arm64 vDSO `getrandom()`** — backported from Linux 6.12.
- ✅ **ADIOS I/O Scheduler** — Adaptive Deadline I/O scheduler set as default.
- ✅ **WQ Power Efficiency** — `CONFIG_WQ_POWER_EFFICIENT_DEFAULT=y` plus PM freezer (1s), s2idle wakeup, and alarmtimer holdoff optimizations.
- ✅ **ZRAM & DAMON** — LZ4 default, CMA recompression allocation, memory tracking, and DAMON reclaim + LRU sorting.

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

If already rooted with BakaSU, KernelSU, or a compatible fork, flash the **AnyKernel3 ZIP directly from the manager** or a Kernel Flasher app and reboot.

### Method 3 — Manual Boot Image Patching

```bash
# 1. Unpack current boot image
./magiskboot unpack boot.img

# 2. Extract Image.gz from the AnyKernel3 zip and replace kernel
cp Image.gz kernel

# 3. Repack
./magiskboot repack boot.img

# 4. Flash the patched image
fastboot flash boot new-boot.img
```

### Method 4 — Wild KSU Manager

1. Open **Wild KSU** → **Install → GKI → Patch boot image**.
2. Select the **AnyKernel3 ZIP**, then select your stock `boot.img`.
3. Flash the resulting patched boot image via Kernel Flasher or `fastboot flash boot`.

## 🔧 Building from Source

```bash
# 1. Clone the repository with its submodules
git clone --recurse-submodules https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold.git
cd gilt_kernel_xiaomi_gold

# 2. Set up the build environment (clang/LLVM with the integrated assembler)
export ARCH=arm64
export LLVM=1
export LLVM_IAS=1
export CROSS_COMPILE=aarch64-linux-gnu-

# 3. Generate defconfig
make O=out gilt_defconfig LOCALVERSION=""

# 4. Build the kernel and modules
make O=out -j"$(nproc)" LOCALVERSION="" Image.gz modules
```

Output kernel image will be at `out/arch/arm64/boot/Image.gz`. Submodules (`BakaSU`, `Baseband-guard`, `susfs4ksu`) must be initialized, so run `git submodule update --init --recursive` if you cloned without `--recurse-submodules`.

### 🤖 Continuous Integration

The workflow in [build.yml](.github/workflows/build.yml) builds `gilt_defconfig` with LLVM/Clang + `ccache`, verifies required Kconfig symbols, enforces zero CRC drift across exported symbols against `android/abi_gki_aarch64.stg`, and packages a boot-only `*-AnyKernel3.zip` artifact (with an optional `publish_release` toggle to publish to the `latest` GitHub Release).

## 🔍 Troubleshooting

| Issue | Solution |
|---|---|
| **Bootloop after flashing** | Boot to recovery or fastboot and restore your backed-up `boot.img`: `fastboot flash boot boot.img` |
| **No root access** | Install a supported manager (`BakaSU`, `KernelSU-Next`, `KernelSU`, or `KowSU`) and reboot |
| **App detects root (Play Integrity)** | Enable DenyList / SUSFS hiding features in your manager and SUSFS module |
| **Modules do not mount via ZeroMount** | Ensure you have a compatible ZeroMount userspace module installed |
| **Wi-Fi / BT broken** | Restore your ROM's matching `boot.img` and re-flash only the AnyKernel3 zip; do not flash mismatched `vendor_boot` images |

If none of these work, collect logs (`dmesg`, `logcat`) and open an issue on GitHub.

## 🛠️ Kernel Information

| Codename | Device | Kernel | Root Method |
|---|---|---|---|
| `gold` | Redmi Note 13 5G / 13R Pro | 6.6.143 | BakaSU (Multi-Manager) |
| `iron` | POCO X6 Neo | 6.6.143 | BakaSU (Multi-Manager) |

Both codenames share the same image, built from `android15-6.6` (`CONFIG_LOCALVERSION="-android15-8-gilt"`).

## 🔗 Useful Links

- [GitHub Actions Builds](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/actions/workflows/build.yml)
- [GitHub Releases](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/releases)
- [AnyKernel3 — osm0sis](https://github.com/osm0sis/AnyKernel3)

## 🤝 Contributing

Contributions are welcome. Here's how you can help:

- **Bug reports** — open an issue with device model, OS version, logs, and steps to reproduce.
- **Code contributions** — fork the repo, keep commits small and single-topic so they forward-port cleanly to newer GKI trees, and submit a pull request.
- **Verification** — ensure `Verify Kernel` and the `android/abi_gki_aarch64.stg` KABI gate pass with zero drifted symbols.

## 🙏 Credits

- **KernelSU** — [tiann](https://github.com/tiann/KernelSU)
- **BakaSU** — [Baka-SU](https://github.com/Baka-SU/BakaSU)
- **Multi-Manager Reference** — [WildKernels](https://github.com/WildKernels/GKI_KernelSU_SUSFS)
- **SUSFS** — [simonpunk](https://gitlab.com/simonpunk/susfs4ksu)
- **Sultan Kernels (CASS & PM tuning)** — [kerneltoast](https://github.com/kerneltoast)
- **ZeroMount** — [Enginex0](https://github.com/Enginex0/zeromount)
- **ADIOS I/O Scheduler** — Masahito Suzuki (firelzrd)
- **Baseband-Guard** — [vc-teahouse](https://github.com/vc-teahouse/Baseband-guard)
- **DroidSpaces-OSS & USB Arsenal** — [ravindu644](https://github.com/ravindu644)
- **AnyKernel3** — [osm0sis](https://github.com/osm0sis/AnyKernel3)
- **Origin-Kernel (optimizations & README inspiration)** — [zer0static / samakshkambxj](https://github.com/zer0static/Origin-Kernel)

Thanks to all contributors, testers, and the Redmi Note 13 5G / POCO X6 Neo community.

## ⭐ Like My Work?

If you found **Gilt Kernel** useful, consider giving the repo a **star** on GitHub — it helps support the project!

## ⚠️ Disclaimer

Flashing a custom kernel involves inherent risks, including bootloops, data loss, or device failure. Unlocking the bootloader or modifying system software may also affect warranty or service eligibility.

Always back up your data and stock `boot.img` before flashing. Supported `gold` / `iron` codenames share the same image, so do not flash it on any other device.

**Proceed at your own risk.**
