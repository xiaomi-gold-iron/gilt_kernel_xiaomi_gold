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
- [Features](#-root--security)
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

Gilt Kernel is built with a focus on **maximum performance, low-latency responsiveness, stability, hardware control, and stealth** for MediaTek MT6833 (Dimensity 6080) Xiaomi devices (`gold` / `iron`).

Built on **Android 17 (`Linux 6.18.70`)** together with in-tree MT6833/`gold` vendor modules, DTBs, `dtbo`, and `vendor_dlkm`, Gilt Kernel supports both **Stock HyperOS (`OS3.0.x`)** and **AOSP / LineageOS** ROMs while staying **GKI KABI-compliant**. Both **KSU (BakaSU + SUSFS + NoMount + Baseband-Guard)** and **Non-KSU (OSS)** AnyKernel3 builds are provided.

## 💡 Why Gilt Kernel?

Stock prebuilt MediaTek GKI kernels keep conservative defaults and lack features power users expect. Gilt Kernel fills that gap:

- **Root done right (or clean Non-KSU)** — Dual builds: BakaSU with Multi-Manager support (`BakaSU`, `KernelSU-Next`, `KernelSU`, `KowSU`), SUSFS, NoMount, and Baseband-Guard, plus a clean Non-KSU (OSS) variant.
- **Maxed-out performance & responsiveness** — EEM-calibrated CPU/GPU/CCI/DRAM overclocking (Big A76 2.60 GHz, Little A55 2.11 GHz, CCI 1.69 GHz, Mali-G57 MC2 1.20 GHz), BORE 6.6.1 + CASS (wired to MediaTek EAS/VIP/FPSGO hooks) + SBalance IRQ balancer, 1000 Hz tick, ADIOS default I/O scheduler, and RT FIFO touch pipeline tuning.
- **Modern low-latency networking** — Enforced BBRv3 with native `fq` EDT pacing, low-latency TCP/socket defaults, AmneziaWG VPN, FQ-PIE/PIE/CAKE qdiscs, IPSet, IPv6 NAT, and TTL/HL manipulation out of the box.
- **Hardware control & audio/display tuning** — Built-in MT6359 Hi-Fi DAC bias mode, Sound Control gain knobs, KCAL display calibration (`DISP_CCORR0`), Force Fast Charge, Bypass Charging, and Xiaomi Touch tuning sysfs nodes.
- **Boot + Vendor Modules GKI compatibility** — Verified against `gki/aarch64/abi.stg` on every CI build, supporting both **Stock HyperOS (`OS3.0.x`)** and **AOSP / LineageOS** with AnyKernel3 flashing `boot`, injecting matching `vendor_boot` modules/DTB on-device, and updating `vendor_dlkm` and `dtbo`.

## 📱 Supported Devices

| Device | Codename | Status |
|---|---|---|
| Redmi Note 13 5G | `gold`, `gold_in`, `gold_cn` | 🟢 Supported |
| Redmi Note 13R Pro 5G | `gold`, `gold_cn` | 🟢 Supported |
| POCO X6 Neo 5G | `iron`, `iron_gl` | 🟢 Supported |

> **Important:** The same kernel image boots all `gold` / `iron` variants listed above across both **Stock HyperOS (`OS3.0.x`)** and **AOSP / LineageOS** ROMs. It is built for this MT6833 family only — do not flash it on any other Xiaomi or Redmi device.

### 🔐 Root & Security

- [**BakaSU**](https://github.com/Baka-SU/BakaSU) — KernelSU-based root solution operating in kernel mode with **Multi-Manager Support**, working with `BakaSU`, [KernelSU-Next](https://github.com/KernelSU-Next/KernelSU-Next), [KernelSU](https://github.com/tiann/KernelSU), and [KowSU](https://github.com/deepongi-labs/KernelSU-KoWSU).
- [**SUSFS**](https://gitlab.com/simonpunk/susfs4ksu) — kernel-side hiding adapted for Android 17 (`Linux 6.18`): suspicious paths and mounts, kstat spoofing, open redirect, suspicious maps, uname/cmdline spoofing, and AVC/symbol hiding.
- [**NoMount**](https://github.com/maxsteeel/nomount) — VFS path redirection and virtual file injection without polluting mount tables, coexisting with SUSFS and Linux 6.18 `mnt_idmap`.
- [**Baseband-Guard**](https://github.com/vc-teahouse/Baseband-guard) — LSM-based protection that blocks unauthorized writes to critical partitions and device nodes while preserving recovery partition flashing.
- **Namespace & arm64 hardening** — restricted unprivileged `userns` creation (`CAP_SYS_ADMIN`) and 16-byte aligned arm64 `clear_page`.

### ⚡ Performance & Overclocking

- **CPU, GPU, CCI & DRAM Overclocking** — EEM-calibrated **Big Cortex-A76 2600 MHz** (@ 1.05 V), **Little Cortex-A55 2106 MHz**, **CCI 1690 MHz**, and **Mali-G57 MC2 1200 MHz** (`mfgpll` `div=1` threshold raised to 1.50 GHz), paired with DRAM OPP 1 floor sync (`cm-mgr-cpu-opp-to-dram`) for the top Big OPPs, PowerHAL max-freq promotion to OC caps, and lifted `XM_THERM` / ATM thermal ceilings.
- **BORE 6.6.1 + CASS + MTK EAS/VIP/FPSGO** — Burst-Oriented Response Enhancer (`CONFIG_SCHED_BORE=y`) paired with CASS capacity-aware CFS + RT scheduling wired into MediaTek's `android_rvh_select_task_rq_fair` vendor hook for full EAS/VIP/FPSGO integration, aligned with MT6833's 6+2 DynamIQ topology (`SCHED_SMT`, `SCHED_CLUSTER`, and `CACHE_HOT_BUDDY` disabled).
- **1000 Hz Tick, Local Workqueues & SBalance** — `CONFIG_HZ_1000=y` for 1 ms scheduler/timer granularity, cache-hot local workqueues (`CONFIG_WQ_POWER_EFFICIENT_DEFAULT` disabled), `CONFIG_IRQ_SBALANCE=y` dynamic IRQ affinity balancing, and 1 ms `cpufreq_v2` scaling cadence.
- **Max Touch Responsiveness** — real-time `SCHED_FIFO` SPI controller (`spi-mt65xx` `master->rt = true`, 1000 ms autosuspend), RT FIFO + `WQ_HIGHPRI` `touch_boost` (`boost_up=1`), and `FT3683G` `WQ_HIGHPRI` workqueue with 30 s `Touch_Active_MODE` active scanning.
- **Mali-G57 (`r49p1`) Customer Release** — release-profile GPU build (`MALI_CUSTOMER_RELEASE=1`) with MediaTek MGMM (`CONFIG_MALI_MTK_MGMM`) enabled.
- **ADIOS I/O Scheduler** — Adaptive Deadline I/O Scheduler with learning-based latency modeling, set as the default multi-queue scheduler (`CONFIG_MQ_IOSCHED_DEFAULT_ADIOS`).
- **arm64 vDSO `getrandom()`** — native Linux 6.18 userspace ChaCha20 fast-key-erasure RNG (`__kernel_getrandom`) eliminating syscall overhead once the kernel CRNG is ready.
- **PM Tuning & Boeffla Generic Wakelock Blocker** — 1 s PM freezer timeout, deduplicated s2idle wakeups, shorter alarmtimer holdoff, and `/sys/class/misc/boeffla_wakelock_blocker/` for suppressing noisy wakeup sources without breaking GKI KABI.

### 🎛️ Hardware Controls & Audio / Display Tuning

- **MT6359 Hi-Fi Audio & Sound Control** — Hi-Fi low-noise DAC bias mode enabled by default (`/sys/kernel/sound_control/hp_hifi_mode`) alongside hardware-clamped gain knobs at `/sys/kernel/sound_control/{headphone,lineout,earpiece,mic}_gain`.
- **KCAL Display Color Calibration** — live RGB, min, saturation, value, contrast, and hue calibration under `kcal_ctrl.0` wired directly into MediaTek `DISP_CCORR0` `rgb_matrix` with CMDQ flush.
- **Charger Controls** — `usb/force_fast_charge` (unlocks CDP current on SDP USB ports) and `battery/bypass_charging` (alias over `cmd_discharging`).
- **Xiaomi Touch Sysfs Knobs** — `game_mode`, `touch_sensitivity`, `touch_tolerance`, `touch_up_threshold`, `touch_report_rate`, and `double_tap` exposed in `xiaomi_touch`.

### 🧠 Memory & Storage

- **ZRAM Multi-Backend (`LZ4` [DEFAULT], `LZ4K`, `LZ4KD`, `ZSTD`, `LZO`)** — built-in (`CONFIG_ZRAM=y`, `CONFIG_ZSMALLOC=y`) with LZ4 default (`CONFIG_ZRAM_DEF_COMP_LZ4`), added `LZ4K` and `LZ4KD` backends, multi-compression streams, writeback, CMA recompression allocation, block memory tracking, and zero-cluster swap readahead (`page-cluster=0`) for low-latency ZRAM paging.
- **DAMON, MGLRU & MM Tuning** — MGLRU forced on by default, `DAMON_VADDR`/`DAMON_PADDR` + DAMON reclaim + LRU sorting, `vm.vfs_cache_pressure=50`, `CONFIG_EROFS_FS_PCPU_KTHREAD_HIPRI=y`, proactive compaction watermark tuning, costly-order socket pressure filtering, and THP/khugepaged/filemap tuning.
- **F2FS & JBD2 Tuning** — 50 ms F2FS urgent GC sleep, 20 `min_fsync_blocks` threshold, and 30 s JBD2 max commit age to batch metadata writes and reduce foreground I/O stalls.
- **TMPFS_XATTR & TMPFS_POSIX_ACL** — extended attributes and POSIX ACLs for tmpfs.

### 🌐 Networking

- **Enforced BBRv3 [DEFAULT]** — `CONFIG_DEFAULT_BBR3=y` (`CONFIG_DEFAULT_TCP_CONG="bbr3"`), with `CONFIG_TCP_CONG_BIC` removed so userspace init scripts cannot downgrade TCP congestion control to `bic`.
- **FQ [DEFAULT], FQ-PIE, FQ-CoDel, PIE & CAKE** — `CONFIG_DEFAULT_FQ=y` for native BBRv3 Earliest Departure Time (EDT) pacing, with `FQ-PIE`, `FQ-CoDel`, `PIE`, and `CAKE` qdiscs available.
- **Low-Latency TCP & Socket Defaults** — `tcp_slow_start_after_idle=0`, `tcp_fastopen=3`, `tcp_ecn=1` (with fallback), `tcp_mtu_probing=1`, `tcp_notsent_lowat=131072`, 16 MB `rmem_max`/`wmem_max`, `netdev_budget=600`, `netdev_max_backlog=4096`, and `_SK_MEM_PACKETS` increased from 256 to 1024.
- **AmneziaWG VPN** — built-in obfuscated WireGuard kernel driver (`CONFIG_AMNEZIAWG=y`) with isolated symbols.
- **IPSet, IPv6 NAT & TTL/HL Target** — full IPSet family, IPv6 NAT/Masquerade, and IPv4 TTL / IPv6 Hop Limit manipulation (`IP_NF_TARGET_TTL`, `IP6_NF_TARGET_HL`).

### 🐧 Advanced & Filesystems

- [**DroidSpaces-OSS**](https://github.com/ravindu644/Droidspaces-OSS) — container support backed by `USER_NS`, `SYSVIPC`, `POSIX_MQUEUE`, `IPC_NS`, `MACVLAN`, and `ANDROID_BINDERFS`.
- [**USB Arsenal**](https://github.com/ravindu644/USB-Arsenal) — ConfigFS USB gadget HID, UAC2, MIDI, and UVC support.
- **NTSync** — native Linux 6.18 Windows NT synchronization primitives (`/dev/ntsync`).
- **NTFS3 & CIFS/SMB** — native kernel `NTFS3` (`CONFIG_NTFS3_FS=y`, LZX/XPRESS compression, POSIX ACL) and `CIFS/SMB` (`CONFIG_CIFS=y`, POSIX/XATTR) filesystem support.

## ✅ Recently Landed

- ✅ **EEM-Calibrated CPU/GPU/CCI/DRAM Overclocking** — Big A76 **2600 MHz** (@ 1.05 V) with synced DRAM OPP 1 floor, Little A55 **2106 MHz**, CCI **1690 MHz**, Mali-G57 MC2 **1200 MHz** (`MALI_CUSTOMER_RELEASE=1`), PowerHAL OC cap promotion, and lifted `XM_THERM` / ATM ceilings.
- ✅ **Max Touch Responsiveness Pipeline** — `spi-mt65xx` RT FIFO (`master->rt = true`, 1000 ms autosuspend), RT FIFO + `WQ_HIGHPRI` `touch_boost` (`boost_up=1`), and `FT3683G` `WQ_HIGHPRI` + 30 s `Touch_Active_MODE`.
- ✅ **BORE 6.6.1, CASS + MTK EAS/VIP/FPSGO & SBalance** — BORE 6.6.1 burst scheduler, CASS wired into `android_rvh_select_task_rq_fair` for full MTK EAS/VIP/FPSGO support, SBalance dynamic IRQ balancer, 1000 Hz tick, cache-hot local workqueues, and MT6833 6+2 DynamIQ topology alignment.
- ✅ **Enforced BBRv3 + `fq` EDT Pacing + AmneziaWG** — `bbr3` default TCP (with `bic` removed), `fq` default qdisc, low-latency TCP/socket tuning (`16 MB` buffers, TFO, ECN, zero slow-start after idle), and built-in AmneziaWG VPN.
- ✅ **Hardware Tuning Knobs** — MT6359 Hi-Fi DAC bias mode (on by default) + Sound Control gains, KCAL `DISP_CCORR0` calibration, Force Fast Charge & Bypass Charging, and Xiaomi Touch sysfs nodes.
- ✅ **ZRAM `LZ4K`/`LZ4KD`, NTFS3 & CIFS** — `LZ4K`/`LZ4KD` ZRAM backends, zero-cluster swap readahead (`page-cluster=0`), native `NTFS3` (LZX/XPRESS/ACL), and `CIFS/SMB`.
- ✅ **Dual KSU & Non-KSU Builds + Stock HyperOS Support** — BakaSU Multi-Manager + SUSFS + NoMount + Baseband-Guard build alongside a clean Non-KSU (OSS) build, supporting both Stock HyperOS (`OS3.0.x`) and AOSP / LineageOS with MiTEE KeyMint AVB metadata.

## 📲 Installation

### Prerequisites

- **Unlocked bootloader**
- **Backup of your current `boot.img`**
- For the **KSU** build: a supported KernelSU-compatible manager app (`BakaSU` / `KernelSU-Next` / `KernelSU` / `KowSU`)

### Method 1 — Custom Recovery (`adb sideload` / ZIP flash)

1. Download either the **KSU** or **Non-KSU (OSS)** `*-AnyKernel3.zip` archive from [GitHub Actions](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/actions/workflows/build.yml) or [Releases](https://github.com/xiaomi-gold-iron/gilt_kernel_xiaomi_gold/releases).
2. Clean up any conflicting previous root setup:
   - **Magisk:** fully uninstall before flashing.
   - **KSU LKM:** restore your stock `boot.img` before switching.
3. Boot to recovery and flash via `adb sideload <kernel>-AnyKernel3.zip` (or Install ZIP). AnyKernel3 automatically flashes `boot` (with AVB `security_patch` metadata for MiTEE KeyMint), injects matching `vendor_boot` modules/DTB, and updates `vendor_dlkm` and `dtbo`.
4. If using the KSU variant, install your preferred supported KernelSU manager app and reboot.

> [!NOTE]
> **In-OS manager flashing (BakaSU / KernelSU Manager / Kernel Flasher apps) is not supported on `gold` / `iron`:** Xiaomi's bootloader enables UFS Secure Write Protect on LUN 2 (`boot`, `vendor_boot`, `dtbo`) when booting Android, and `/vendor_dlkm` is mounted read-only. Flash AnyKernel3 from **Custom Recovery** instead.

### Method 2 — Manual Boot Image Patching (Fastboot)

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

The workflow in [build.yml](.github/workflows/build.yml) builds both **Non-KSU (OSS)** and **KSU (BakaSU + SUSFS + NoMount + Baseband-Guard)** variants from `gilt_defconfig` with LLVM/Clang + Rust + `ccache`, verifies required Kconfig symbols, enforces zero CRC drift across exported symbols against `gki/aarch64/abi.stg`, builds all shared MT6833/`gold` vendor modules and DTBs once, embeds `avbtool` `com.android.build.boot.security_patch` metadata (`boot_avb_tail.bin`) for MiTEE KeyMint compatibility, and packages both `*-AnyKernel3.zip` archives plus `boot.img`, `dtbo.img`, `vendor_dlkm.img`, and `gilt-6.18-vendor-modules` (with an optional `publish_release` toggle to publish both AnyKernel3 zips to the `latest` GitHub Release). For inline ROM source builds, use `gold_defconfig`.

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

| Codename | Device | Kernel | Variants | ROM Support |
|---|---|---|---|---|
| `gold` | Redmi Note 13 5G / 13R Pro 5G | 6.18.70 | KSU (BakaSU Multi-Manager) & Non-KSU (OSS) | Stock HyperOS (`OS3.0.x`) & AOSP / LineageOS |
| `iron` | POCO X6 Neo | 6.18.70 | KSU (BakaSU Multi-Manager) & Non-KSU (OSS) | Stock HyperOS (`OS3.0.x`) & AOSP / LineageOS |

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

- **Initial bringup of in-tree kernel modules & `6.12-android16` reference** — [Star-caorui](https://github.com/Star-caorui)
- **KernelSU** — [tiann](https://github.com/tiann/KernelSU)
- **BakaSU** — [Baka-SU](https://github.com/Baka-SU/BakaSU)
- **Multi-Manager Reference** — [WildKernels](https://github.com/WildKernels/GKI_KernelSU_SUSFS)
- **SUSFS** — [simonpunk](https://gitlab.com/simonpunk/susfs4ksu)
- **Sultan Kernels (CASS, SBalance & PM tuning)** — [kerneltoast](https://github.com/kerneltoast)
- **NoMount** — [maxsteeel](https://github.com/maxsteeel/nomount)
- **BORE Scheduler & ADIOS I/O Scheduler** — Masahito Suzuki (firelzrd)
- **AmneziaWG** — [Amnezia VPN](https://github.com/amnezia-vpn/amneziawg-linux-kernel-module)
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
