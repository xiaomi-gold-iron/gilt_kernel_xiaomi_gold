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

split_boot;
flash_boot;
