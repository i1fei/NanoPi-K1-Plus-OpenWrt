#!/bin/sh
set -eu

SOURCE_DIR=${1:?source directory is required}
ROOT_DIR=${2:?project directory is required}
PATCH_MODE=${3:-recovery}
PATCH_DIR="$ROOT_DIR/patches/nanopi-k1-plus"

install -D -m 0644 \
	"$PATCH_DIR/001-add-k1-plus-dts.patch" \
	"$SOURCE_DIR/target/linux/sunxi/patches-6.18/950-add-k1-plus-dts.patch"
echo "STAGED 001-add-k1-plus-dts.patch as Linux 6.18 patch 950"

for patch in \
	"$PATCH_DIR/002-add-k1-plus-device-profile.patch" \
	"$PATCH_DIR/003-add-k1-plus-network.patch" \
	"$PATCH_DIR/004-add-stage-a-console-support.patch" \
	"$PATCH_DIR/006-restore-k1-plus-hardware-foundation.patch" \
	"$PATCH_DIR/015-pad-k1-plus-sdcard-rootfs-tail.patch"; do
	[ -f "$patch" ] || { echo "missing patch: $patch" >&2; exit 1; }
	git -C "$SOURCE_DIR" apply --check "$patch"
	git -C "$SOURCE_DIR" apply "$patch"
	echo "APPLIED $(basename "$patch")"
done

if [ "$PATCH_MODE" = "rtl8189es_inert" ] || [ "$PATCH_MODE" = "rtl8189es_inert_v3" ]; then
	patch="$PATCH_DIR/007-stabilize-k1-plus-rtl8189es-radio.patch"
	[ -f "$patch" ] || { echo "missing patch: $patch" >&2; exit 1; }
	git -C "$SOURCE_DIR" apply --check "$patch"
	git -C "$SOURCE_DIR" apply "$patch"
	echo "APPLIED $(basename "$patch")"
fi

# v3: additional delayed-inert patch on top of 007
if [ "$PATCH_MODE" = "rtl8189es_inert_v3" ]; then
	patch="$PATCH_DIR/011-v3-delayed-inert-rtl8189es-wifi.patch"
	[ -f "$patch" ] || { echo "missing patch: $patch" >&2; exit 1; }
	git -C "$SOURCE_DIR" apply --check "$patch"
	git -C "$SOURCE_DIR" apply "$patch"
	echo "APPLIED $(basename "$patch")"
fi

install -D -m 0644 \
	"$PATCH_DIR/012-limit-rtl8189es-sdio-rx-dpc.patch" \
	"$SOURCE_DIR/package/kernel/rtl8189es/patches/012-limit-rtl8189es-sdio-rx-dpc.patch"
echo "STAGED 012-limit-rtl8189es-sdio-rx-dpc.patch as rtl8189es package patch"

install -D -m 0644 \
	"$PATCH_DIR/013-timeout-rtl8189es-bips-close.patch" \
	"$SOURCE_DIR/package/kernel/rtl8189es/patches/013-timeout-rtl8189es-bips-close.patch"
echo "STAGED 013-timeout-rtl8189es-bips-close.patch as rtl8189es package patch"

install -D -m 0644 \
	"$PATCH_DIR/014-rtl8189es-runtime-trace.patch" \
	"$SOURCE_DIR/package/kernel/rtl8189es/patches/014-rtl8189es-runtime-trace.patch"
echo "STAGED 014-rtl8189es-runtime-trace.patch as rtl8189es package patch"

install -D -m 0644 \
	"$PATCH_DIR/016-fstools-ramoverlay-on-mount-failure.patch" \
	"$SOURCE_DIR/package/system/fstools/patches/016-fstools-ramoverlay-on-mount-failure.patch"
echo "STAGED 016-fstools-ramoverlay-on-mount-failure.patch as fstools package patch"

if [ "$PATCH_MODE" = "rtl8189es_inert" ] || [ "$PATCH_MODE" = "rtl8189es_inert_v3" ]; then
	install -D -m 0755 \
		"$ROOT_DIR/diagnostics/collect-task-census.sh" \
		"$SOURCE_DIR/files/root/collect-task-census.sh"
	echo "STAGED collect-task-census.sh in /root"
fi

OVERLAY_DIR="$ROOT_DIR/overlays/$PATCH_MODE/files"
if [ -d "$OVERLAY_DIR" ]; then
	mkdir -p "$SOURCE_DIR/files"
	cp -R "$OVERLAY_DIR/." "$SOURCE_DIR/files/"
	echo "COPIED overlay files for $PATCH_MODE"
fi

# Packages missing from the pinned source tree but required by feed packages
# (feed glib2 2.88.1, pulled in by bluez, hard-depends on libffi).
if [ -d "$ROOT_DIR/packages" ]; then
	cp -R "$ROOT_DIR/packages/." "$SOURCE_DIR/package/"
	echo "COPIED repo packages into source package tree"
fi

if [ "$PATCH_MODE" = "wifi_compat" ] || [ "$PATCH_MODE" = "wifi_compat_v2" ]; then
	for patch in \
		"$PATCH_DIR/007-stabilize-k1-plus-rtl8189es-radio.patch" \
		"$PATCH_DIR/008-fix-k1-plus-runtime-radio-generation.patch" \
		"$PATCH_DIR/009-add-k1-plus-wifi-compat-policy.patch" \
		"$PATCH_DIR/010-fix-k1-plus-single-phy-fallback.patch" \
		"$PATCH_DIR/012-reuse-k1-plus-existing-wlan0.patch"; do
		[ -f "$patch" ] || { echo "missing patch: $patch" >&2; exit 1; }
		git -C "$SOURCE_DIR" apply --check "$patch"
		git -C "$SOURCE_DIR" apply "$patch"
		echo "APPLIED $(basename "$patch")"
	done
fi

# This file is a patch for the separately downloaded U-Boot source. The
# OpenWrt package applies files in this directory after extracting U-Boot.
install -D -m 0644 \
	"$PATCH_DIR/005-add-k1-plus-uboot.patch" \
	"$SOURCE_DIR/package/boot/uboot-sunxi/patches/310-add-k1-plus-uboot.patch"
echo "STAGED 005-add-k1-plus-uboot.patch as U-Boot package patch 310"
