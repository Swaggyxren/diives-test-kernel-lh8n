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

# 1. Replace kernel Image.gz in boot$SLOT while preserving existing ramdisk
split_boot;
flash_boot;

# 2. Flash 6.6 vendor_boot (DTB + first-stage/GPU modules) and dtbo
flash_generic vendor_boot;
flash_generic dtbo;

# 3. Install KernelSU/Magisk vendor overlay module (6.6 vendor_modules + Mali r49p1 / Vulkan 1.3)
if [ -d "$AKHOME/vendor_overlay" ]; then
  MODDIR=/data/adb/modules/diives-lh8n-vendor;
  if [ -d /data/adb ] || mkdir -p /data/adb/modules 2>/dev/null; then
    ui_print " " "Installing vendor overlay module (6.6 modules + Mali r49p1 / Vulkan 1.3)...";
    rm -rf "$MODDIR";
    mkdir -p "$MODDIR/system/vendor";
    cp -af "$AKHOME/vendor_overlay/." "$MODDIR/system/vendor/";
    # AOSP init's insmod uses O_NOFOLLOW and rejects symlinks; install module aliases as real files
    [ -f "$MODDIR/system/vendor/lib/modules/wlan_drv_gen4m_6833.ko" ] && rm -f "$MODDIR/system/vendor/lib/modules/wlan_drv_gen4m.ko" && cp -f "$MODDIR/system/vendor/lib/modules/wlan_drv_gen4m_6833.ko" "$MODDIR/system/vendor/lib/modules/wlan_drv_gen4m.ko";
    [ -f "$MODDIR/system/vendor/lib/modules/fmradio_drv_mt6631_6635.ko" ] && rm -f "$MODDIR/system/vendor/lib/modules/fmradio_drv_mt6631.ko" && cp -f "$MODDIR/system/vendor/lib/modules/fmradio_drv_mt6631_6635.ko" "$MODDIR/system/vendor/lib/modules/fmradio_drv_mt6631.ko";

    cat <<'MODEOF' > "$MODDIR/module.prop"
id=diives-lh8n-vendor
name=diives-test-kernel LH8n Vendor Overlay
version=v1
versionCode=1
author=Swaggyxren
description=6.6 GKI vendor modules + Mali r49p1 / Vulkan 1.3 userspace for TECNO LH8n (MT6833)
MODEOF

    cat <<'PFDEOF' > "$MODDIR/post-fs-data.sh"
#!/system/bin/sh
MODDIR=${0%/*}
chcon -R u:object_r:vendor_file:s0 "$MODDIR/system/vendor" 2>/dev/null
chcon -R u:object_r:vendor_configs_file:s0 "$MODDIR/system/vendor/etc" 2>/dev/null
chcon u:object_r:same_process_hal_file:s0 "$MODDIR/system/vendor/lib/egl" "$MODDIR/system/vendor/lib64/egl" 2>/dev/null
chcon u:object_r:vendor_hal_file:s0 "$MODDIR/system/vendor/lib/hw" "$MODDIR/system/vendor/lib64/hw" 2>/dev/null
for f in \
  "$MODDIR/system/vendor/lib64/egl/libGLES_mali.so" \
  "$MODDIR/system/vendor/lib64/hw/vulkan.mali.so" \
  "$MODDIR/system/vendor/lib64/libged.so" \
  "$MODDIR/system/vendor/lib64/libgpud.so" \
  "$MODDIR/system/vendor/lib64/android.hardware.graphics.common-V5-ndk.so" \
  "$MODDIR/system/vendor/lib64/android.hardware.graphics.allocator-V2-ndk.so" \
  "$MODDIR/system/vendor/lib64/android.hardware.common-V2-ndk.so" \
  "$MODDIR/system/vendor/lib64/libcxx.so" \
  "$MODDIR/system/vendor/lib64/libcuti1s.so" \
  "$MODDIR/system/vendor/lib64/libgpu_au0.so" \
  "$MODDIR/system/vendor/lib64/libgpu_aux.so" \
  "$MODDIR/system/vendor/lib/egl/libGLES_mali.so" \
  "$MODDIR/system/vendor/lib/hw/vulkan.mali.so" \
  "$MODDIR/system/vendor/lib/libged.so" \
  "$MODDIR/system/vendor/lib/libgpud.so" \
  "$MODDIR/system/vendor/lib/android.hardware.graphics.common-V5-ndk.so" \
  "$MODDIR/system/vendor/lib/android.hardware.graphics.allocator-V2-ndk.so" \
  "$MODDIR/system/vendor/lib/android.hardware.common-V2-ndk.so" \
  "$MODDIR/system/vendor/lib/libcxx.so" \
  "$MODDIR/system/vendor/lib/libcuti1s.so" \
  "$MODDIR/system/vendor/lib/libgpu_au0.so" \
  "$MODDIR/system/vendor/lib/libgpu_aux.so"; do
  [ -f "$f" ] && chcon u:object_r:same_process_hal_file:s0 "$f" 2>/dev/null
done
if [ -f "$MODDIR/system/vendor/lib/modules/modules.load" ]; then
  while read -r m; do
    [ -z "$m" ] && continue
    [ -f "$MODDIR/system/vendor/lib/modules/$m" ] && insmod "$MODDIR/system/vendor/lib/modules/$m" 2>/dev/null
  done < "$MODDIR/system/vendor/lib/modules/modules.load"
fi
PFDEOF

    chmod 755 "$MODDIR" "$MODDIR/post-fs-data.sh";
    chmod 644 "$MODDIR/module.prop";
    set_perm_recursive 0 0 755 644 "$MODDIR/system";
    ln -sf "./system/vendor" "$MODDIR/vendor";
    sh "$MODDIR/post-fs-data.sh" 2>/dev/null || true;
    ui_print " " "Vendor overlay module installed to $MODDIR";
  else
    ui_print " " "Warning: /data/adb not accessible; skipped vendor overlay module install.";
  fi;
fi;
