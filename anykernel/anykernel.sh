### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

### AnyKernel setup
properties() { '
kernel.string=diives-test-kernel (LH8n 6.6 GKI)
do.devicecheck=0
do.modules=0
do.systemless=1
do.cleanup=1
do.cleanuponabort=0
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
'; } # end properties

### AnyKernel install
BLOCK=boot;
IS_SLOT_DEVICE=1;
RAMDISK_COMPRESSION=auto;
PATCH_VBMETA_FLAG=auto;

. tools/ak3-core.sh;

# Replace kernel Image.gz in boot$SLOT while preserving existing ramdisk
split_boot;
flash_boot;

# Flash 6.6 vendor_boot (DTB + first-stage/GPU modules) and dtbo
flash_generic vendor_boot;
flash_generic dtbo;
