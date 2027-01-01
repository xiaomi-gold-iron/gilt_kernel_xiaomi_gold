### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

properties() { '
kernel.string=Gilt Kernel by Ayus @ ayusc
do.devicecheck=1
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
device.name1=gold
device.name2=iron
device.name3=gold_in
device.name4=gold_cn
device.name5=iron_gl
supported.versions=15-17
supported.patchlevels=
supported.vendorpatchlevels=
'; }

BLOCK=/dev/block/by-name/boot;
IS_SLOT_DEVICE=1;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

. tools/ak3-core.sh;

ui_print " ";
ui_print "      ____   _   _   _   ";
ui_print "     / ___| (_) | | | |_ ";
ui_print "    | |  _  | | | | | __|";
ui_print "    | |_| | | | | | | |_ ";
ui_print "     \\____| |_| |_|  \\__|";
ui_print " ";
ui_print " A feature-rich custom kernel for Redmi Note 13 5G/13R 5G/Poco X6 Neo 5G.";
ui_print " ";
ui_print " Join: https://t.me/RedmiNote_13Updates";
ui_print " ";

patch_vendor_boot() {
  local vb_block vb_work vr_path comp part_sz new_sz n f p;

  [ -d "$AKHOME/vboot_modules" ] || return 0;

  vb_block="";
  for p in \
    /dev/block/by-name/vendor_boot$SLOT \
    /dev/block/bootdevice/by-name/vendor_boot$SLOT \
    /dev/block/platform/*/by-name/vendor_boot$SLOT \
    /dev/block/platform/*/*/by-name/vendor_boot$SLOT; do
    if [ -e "$p" ]; then
      vb_block="$p";
      break;
    fi;
  done;
  [ -n "$vb_block" ] || abort "Unable to locate vendor_boot$SLOT partition.";

  ui_print " " "$vb_block" "Injecting modules into existing vendor_boot$SLOT...";
  vb_work="$AKHOME/vboot_work";
  rm -rf "$vb_work";
  mkdir -p "$vb_work";
  cd "$vb_work" || abort "Failed to enter vendor_boot work directory.";

  dd if="$vb_block" of="$vb_work/vendor_boot.img" bs=1048576 || abort "Dumping vendor_boot failed.";
  "$BIN/magiskboot" unpack -h "$vb_work/vendor_boot.img" >/dev/null 2>&1;
  vb_rc=$?;
  [ "$vb_rc" -eq 0 ] || [ "$vb_rc" -eq 3 ] || abort "Unpacking vendor_boot failed (rc=$vb_rc).";

  if [ -f "$vb_work/vendor_ramdisk/ramdisk.cpio" ]; then
    vr_path="$vb_work/vendor_ramdisk/ramdisk.cpio";
  elif [ -f "$vb_work/ramdisk.cpio" ]; then
    vr_path="$vb_work/ramdisk.cpio";
  else
    abort "Platform vendor ramdisk not found in vendor_boot.";
  fi;

  comp=$("$BIN/magiskboot" decompress "$vr_path" 2>&1 | grep -v 'raw' | sed -n 's;.*\[\(.*\)\];\1;p');
  if [ -n "$comp" ]; then
    mv -f "$vr_path" "$vr_path.$comp";
    "$BIN/magiskboot" decompress "$vr_path.$comp" "$vr_path" >/dev/null 2>&1;
    if [ $? != 0 ] && $comp --help >/dev/null 2>&1; then
      $comp -dc "$vr_path.$comp" > "$vr_path";
    fi;
    [ -s "$vr_path" ] || abort "Decompressing vendor ramdisk failed.";
    rm -f "$vr_path.$comp";
  fi;

  "$BIN/magiskboot" cpio "$vr_path" "exists lib" || \
    "$BIN/magiskboot" cpio "$vr_path" "mkdir 0755 lib" || \
    abort "Failed to prepare lib directory in vendor ramdisk.";
  set -- "rm -r lib/modules" "mkdir 0755 lib/modules";
  for f in "$AKHOME/vboot_modules/"*; do
    [ -f "$f" ] || continue;
    set -- "$@" "add 0644 lib/modules/$(basename "$f") $f";
  done;
  "$BIN/magiskboot" cpio "$vr_path" "$@" || abort "Injecting modules into vendor ramdisk failed.";

  for fs in $("$BIN/magiskboot" cpio "$vr_path" "ls first_stage_ramdisk" 2>/dev/null | sed -n 's;.*[[:space:]]\(first_stage_ramdisk/fstab[^[:space:]]*\)$;\1;p'); do
    [ -n "$fs" ] || continue;
    rm -f "$vb_work/fstab.tmp" "$vb_work/fstab.new";
    "$BIN/magiskboot" cpio "$vr_path" "extract $fs $vb_work/fstab.tmp" >/dev/null 2>&1 || continue;
    if grep -qE '^[[:space:]]*vendor_dlkm[[:space:]].*,avb(=|[,[:space:]]|$)' "$vb_work/fstab.tmp"; then
      ui_print " " "Disabling dm-verity on vendor_dlkm in $fs...";
      awk '/^[[:space:]]*vendor_dlkm[[:space:]]/ { gsub(/,avb(=[^, \t]*)?/, "") } { print }' \
        "$vb_work/fstab.tmp" > "$vb_work/fstab.new" && mv -f "$vb_work/fstab.new" "$vb_work/fstab.tmp";
      "$BIN/magiskboot" cpio "$vr_path" "add 0644 $fs $vb_work/fstab.tmp" || \
        abort "Patching $fs failed.";
    fi;
    rm -f "$vb_work/fstab.tmp" "$vb_work/fstab.new";
  done;

  if [ -n "$comp" ]; then
    mv -f "$vr_path" "$vr_path.raw";
    "$BIN/magiskboot" compress="$comp" "$vr_path.raw" "$vr_path" >/dev/null 2>&1 || \
      abort "Recompressing vendor ramdisk failed.";
    rm -f "$vr_path.raw";
  fi;

  [ -f "$AKHOME/dtb" ] && cp -f "$AKHOME/dtb" "$vb_work/dtb";

  "$BIN/magiskboot" repack "$vb_work/vendor_boot.img" "$vb_work/vendor_boot-new.img" >/dev/null 2>&1 || \
    abort "Repacking vendor_boot failed.";
  part_sz=$(wc -c < "$vb_work/vendor_boot.img");
  new_sz=$(wc -c < "$vb_work/vendor_boot-new.img");
  [ "$new_sz" -gt 0 ] && [ "$new_sz" -le "$part_sz" ] || \
    abort "New vendor_boot ($new_sz B) exceeds partition ($part_sz B).";

  blockdev --setrw "$vb_block" 2>/dev/null;
  dd if="$vb_work/vendor_boot-new.img" of="$vb_block" bs=1048576 conv=fsync || \
    abort "Flashing vendor_boot$SLOT failed (bootloader write-protects partitions in live Android; flash in recovery or fastboot).";
  sync;
  cd "$AKHOME" || true;
}

is_live_android() {
  [ -n "$(getprop init.svc.zygote 2>/dev/null)" ] && return 0;
  ps -A 2>/dev/null | grep -q '[z]ygote' && return 0;
  ps 2>/dev/null | grep -q '[z]ygote' && return 0;
  return 1;
}

get_ko_vermagic() {
  local ko line bb_bin;

  bb_bin="";
  if [ -x "$AKHOME/tools/busybox" ] && "$AKHOME/tools/busybox" >/dev/null 2>&1; then
    bb_bin="$AKHOME/tools/busybox";
  fi;
  for ko in "$1"/*.ko; do
    [ -f "$ko" ] || continue;
    if [ -n "$bb_bin" ]; then
      line="$("$bb_bin" strings "$ko" 2>/dev/null | "$bb_bin" grep '^vermagic=' | "$bb_bin" head -n 1)";
    else
      line="$(strings "$ko" 2>/dev/null | grep '^vermagic=' | head -n 1)";
    fi;
    [ -n "$line" ] || continue;
    line="${line#vermagic=}";
    echo "${line%% *}";
    return 0;
  done;
  return 1;
}

check_live_vendor_dlkm() {
  local cur_vm zip_vm;

  is_live_android || return 0;
  grep -qE '[[:space:]]/vendor_dlkm[[:space:]]' /proc/mounts 2>/dev/null || return 0;

  zip_vm="$(get_ko_vermagic "$AKHOME/vboot_modules")";
  cur_vm="$(get_ko_vermagic /vendor_dlkm/lib/modules)";
  if [ -z "$cur_vm" ] || [ -z "$zip_vm" ] || [ "$cur_vm" != "$zip_vm" ]; then
    abort "vendor_dlkm is mounted read-only in live Android (installed: ${cur_vm:-unknown}, zip: ${zip_vm:-unknown}). Please flash in recovery.";
  fi;
}

flash_vendor_dlkm() {
  local vd_blk;

  if is_live_android && grep -qE '[[:space:]]/vendor_dlkm[[:space:]]' /proc/mounts 2>/dev/null; then
    ui_print " " "Skipping vendor_dlkm (mounted read-only in live Android; keeping existing modules).";
    ui_print " " "Flash in recovery if vendor_dlkm modules changed.";
    return 0;
  fi;

  if grep -qE '[[:space:]]/vendor_dlkm[[:space:]]' /proc/mounts 2>/dev/null; then
    umount /vendor_dlkm 2>/dev/null || umount -l /vendor_dlkm 2>/dev/null || true;
  fi;
  for vd_blk in "/dev/block/mapper/vendor_dlkm$SLOT" "/dev/block/mapper/vendor_dlkm"; do
    [ -e "$vd_blk" ] && blockdev --setrw "$vd_blk" 2>/dev/null || true;
  done;
  flash_generic vendor_dlkm;
}

check_live_vendor_dlkm;
split_boot;
flash_boot;
sync;
if [ -f boot-new.img ]; then
  b_blk="/dev/block/by-name/boot$SLOT";
  [ -e "$b_blk" ] || b_blk="$BLOCK";
  if [ -e "$b_blk" ]; then
    dd if=boot-new.img of="$b_blk" bs=1048576 conv=fsync || \
      abort "Flashing boot$SLOT failed (bootloader write-protects boot/vendor_boot/dtbo in live Android; flash in recovery or fastboot).";
    if [ -f "$AKHOME/boot_avb_tail.bin" ] && [ "$(blockdev --getsize64 "$b_blk" 2>/dev/null)" = "67108864" ] && [ "$(wc -c < boot-new.img)" -le 67039232 ]; then
      dd if="$AKHOME/boot_avb_tail.bin" of="$b_blk" bs=4096 seek=16367 conv=fsync || true;
    fi;
    sync;
  fi;
fi;
patch_vendor_boot;
flash_vendor_dlkm;
flash_generic dtbo;
