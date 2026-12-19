### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

properties() { '
kernel.string=Gilt Kernel (SUSFS) by Ayus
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
supported.versions=14-17
supported.patchlevels=
supported.vendorpatchlevels=
'; }

BLOCK=/dev/block/by-name/boot;
IS_SLOT_DEVICE=1;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

. tools/ak3-core.sh;

ui_print " ";
ui_print "   ____ _ _ _   ";
ui_print "  / ___(_) | |_ ";
ui_print " | |  _| | | __|";
ui_print " | |_| | | | |_ ";
ui_print "  \\____|_|_|\\__|";
ui_print " ";
ui_print "  Gilt Kernel | Redmi Note 13 5G (gold)";
ui_print " ";

patch_vendor_boot() {
  [ -f "$AKHOME/vendor_boot_mods.tar.gz" ] || return 0;

  local vb_block p f cpio fstab_entry ml mod extra meta k;
  for p in /dev/block/by-name /dev/block/bootdevice/by-name /dev/block/platform/*/by-name /dev/block/platform/*/*/by-name; do
    for f in "vendor_boot$SLOT" vendor_boot; do
      if [ -e "$p/$f" ]; then
        vb_block="$p/$f";
        break 2;
      fi;
    done;
  done;
  [ -n "$vb_block" ] || abort "vendor_boot partition not found. Aborting...";

  ui_print " " "Patching vendor_boot ($vb_block)...";
  rm -rf "$AKHOME/vb_work" "$AKHOME/vb_mods";
  mkdir -p "$AKHOME/vb_work" "$AKHOME/vb_mods";
  tar -xzf "$AKHOME/vendor_boot_mods.tar.gz" -C "$AKHOME/vb_mods" || abort "Failed to extract vendor_boot modules.";

  cd "$AKHOME/vb_work" || abort "Failed to enter vb_work.";
  dd if="$vb_block" of=vendor_boot.img bs=4096 2>/dev/null || cat "$vb_block" > vendor_boot.img;
  $BIN/magiskboot unpack -h vendor_boot.img >/dev/null 2>&1;
  cpio="$AKHOME/vb_work/vendor_ramdisk/ramdisk.cpio";
  [ -f "$cpio" ] || abort "Failed to unpack vendor_boot ramdisk.";

  : > cpio.cmds;
  for fstab_entry in first_stage_ramdisk/system/etc/fstab.mt6833 first_stage_ramdisk/fstab.mt6833; do
    if $BIN/magiskboot cpio "$cpio" "exists $fstab_entry" 2>/dev/null; then
      $BIN/magiskboot cpio "$cpio" "extract $fstab_entry fstab.tmp" >/dev/null 2>&1;
      sed -i -E 's/,avb(=[^,[:space:]]+)?//g; s/avb(=[^,[:space:]]+)?,//g' fstab.tmp;
      echo "add 0644 $fstab_entry fstab.tmp" >> cpio.cmds;
    fi;
  done;

  for ml in lib/modules/modules.load lib/modules/modules.load.recovery; do
    if $BIN/magiskboot cpio "$cpio" "exists $ml" 2>/dev/null; then
      local out_ml;
      out_ml=$(basename "$ml").fixed;
      $BIN/magiskboot cpio "$cpio" "extract $ml ml.orig" >/dev/null 2>&1;
      : > "$out_ml";
      while IFS= read -r mod || [ -n "$mod" ]; do
        mod=$(echo "$mod" | tr -d '\r ');
        [ -z "$mod" ] && continue;
        if [ -f "$AKHOME/vb_mods/$mod" ]; then
          echo "$mod" >> "$out_ml";
        elif [ "$mod" = "mtk-mmdebug-vcp-stub.ko" ] && [ -f "$AKHOME/vb_mods/mtk-mmdebug-vcp.ko" ]; then
          echo "mtk-mmdebug-vcp.ko" >> "$out_ml";
        fi;
      done < ml.orig;
      echo "add 0644 $ml $out_ml" >> cpio.cmds;
    fi;
  done;

  $BIN/magiskboot cpio "$cpio" "ls lib/modules" 2>/dev/null | awk '/\.ko$/ {print $NF}' | while IFS= read -r entry; do
    k=$(basename "$entry");
    if [ -f "$AKHOME/vb_mods/$k" ]; then
      echo "add 0644 lib/modules/$k $AKHOME/vb_mods/$k" >> cpio.cmds;
    else
      echo "rm lib/modules/$k" >> cpio.cmds;
    fi;
  done;

  for extra in mtk-mmdebug-vcp.ko vcp_status_v2.ko mtk-mbox.ko mtk_rpmsg_mbox.ko mtk_tinysys_ipi.ko mediatek-drm-gateic.ko; do
    [ -f "$AKHOME/vb_mods/$extra" ] && echo "add 0644 lib/modules/$extra $AKHOME/vb_mods/$extra" >> cpio.cmds;
  done;
  for meta in modules.dep modules.alias modules.softdep; do
    [ -f "$AKHOME/vb_mods/$meta" ] && echo "add 0644 lib/modules/$meta $AKHOME/vb_mods/$meta" >> cpio.cmds;
  done;

  set --;
  while IFS= read -r cmd; do
    [ -n "$cmd" ] || continue;
    set -- "$@" "$cmd";
    if [ "$#" -ge 40 ]; then
      "$BIN/magiskboot" cpio "$cpio" "$@" >/dev/null 2>&1 || abort "Failed to patch vendor_boot cpio.";
      set --;
    fi;
  done < cpio.cmds;
  if [ "$#" -gt 0 ]; then
    "$BIN/magiskboot" cpio "$cpio" "$@" >/dev/null 2>&1 || abort "Failed to patch vendor_boot cpio.";
  fi;
  $BIN/magiskboot repack vendor_boot.img vendor_boot-new.img >/dev/null 2>&1;
  [ -f vendor_boot-new.img ] || abort "Failed to repack vendor_boot.";
  [ "$(wc -c < vendor_boot-new.img)" -le "$(wc -c < vendor_boot.img)" ] || abort "Repacked vendor_boot exceeds partition size.";

  blockdev --setrw "$vb_block" 2>/dev/null || true;
  dd if=vendor_boot-new.img of="$vb_block" bs=4096 2>/dev/null || abort "Failed to flash vendor_boot.";
  cd "$AKHOME";
}

dump_boot;
repack_ramdisk;
flash_boot;
patch_vendor_boot;

for lp in vendor_dlkm system_dlkm; do
  if [ -f "$AKHOME/${lp}.img" ]; then
    [ -e "/dev/block/mapper/${lp}${SLOT}" ] || $BIN/lptools_static map "${lp}${SLOT}" >/dev/null 2>&1 || true;
    flash_generic "$lp";
  fi;
done;
flash_generic dtbo;
