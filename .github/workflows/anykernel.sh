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
  "$BIN/magiskboot" unpack -h "$vb_work/vendor_boot.img" >/dev/null 2>&1 || abort "Unpacking vendor_boot failed.";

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
  "$BIN/magiskboot" cpio "$vr_path" "exists lib/modules" && \
    "$BIN/magiskboot" cpio "$vr_path" "rm -r lib/modules";
  "$BIN/magiskboot" cpio "$vr_path" "mkdir 0755 lib/modules" || \
    abort "Failed to create lib/modules in vendor ramdisk.";

  set --;
  n=0;
  for f in "$AKHOME/vboot_modules/"*; do
    [ -f "$f" ] || continue;
    set -- "$@" "add 0644 lib/modules/$(basename "$f") $f";
    n=$((n + 1));
    if [ "$n" -ge 20 ]; then
      "$BIN/magiskboot" cpio "$vr_path" "$@" || abort "Injecting modules into vendor ramdisk failed.";
      set --;
      n=0;
    fi;
  done;
  if [ "$n" -gt 0 ]; then
    "$BIN/magiskboot" cpio "$vr_path" "$@" || abort "Injecting modules into vendor ramdisk failed.";
  fi;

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
  dd if="$vb_work/vendor_boot-new.img" of="$vb_block" bs=1048576 || \
    abort "Flashing vendor_boot$SLOT failed.";
  sync;
  cd "$AKHOME" || true;
}

split_boot;
flash_boot;
patch_vendor_boot;
flash_generic vendor_dlkm;
flash_generic dtbo;
