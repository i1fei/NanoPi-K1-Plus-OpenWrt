# rootfs_data persistence audit (squashfs variant)

## Symptom

First boot of the CI-built squashfs image on the NanoPi K1 Plus came up
with a read-only root and no overlay: configuration changes did not
persist across reboots.

## Root cause

The sdcard image is assembled by `target/linux/sunxi/image/gen_sunxi_sdcard_img.sh`,
which writes the squashfs rootfs at the partition offset and ends the
image file there. The region between the squashfs end and the end of the
rootfs partition is therefore not part of the image. When the image is
written onto a card that previously held another image (here: factory
FriendlyWrt data), that tail keeps the stale bytes of the old layout.

fstools `rootdisk` finds a valid f2fs superblock in that stale tail,
reports an existing rootfs_data volume, and `mount_overlay()` fails to
mount it (`inconsistent node block`, EIO). At the pinned fstools
`16718b6e`, `mount_overlay()` returns the error with no fallback, so
`mount_root` continues with no overlay at all.

## Fixes (versioned in this repo)

1. `patches/nanopi-k1-plus/015-pad-k1-plus-sdcard-rootfs-tail.patch` —
   the sdcard image is now zero-padded to the end of the rootfs
   partition, so fstools always sees an uninitialized volume and formats
   it cleanly on first boot (ext4 below `F2FS_MINSIZE`, f2fs above, per
   upstream `use_f2fs()`).
2. `patches/nanopi-k1-plus/016-fstools-ramoverlay-on-mount-failure.patch` —
   `mount_overlay()` now falls back to `ramoverlay()` when the overlay
   filesystem cannot be mounted, matching the existing fallback for
   `mount_move`/`fopivot` failures, so a bad tail can never silently
   produce a read-only root.

## Verification state

- Board (runtime, 2026-12-04): reformatting the tail as ext4 and
  re-running the overlay bring-up restored persistence — verified live
  on the device over COM9. This is a runtime repair only; it is replaced
  by a clean first-boot format once the padded image is flashed.
- Image (source fix): both patches pass `git apply --check` against the
  pinned source tree and the pinned fstools commit. NOT yet verified on
  hardware — requires flashing a CI build that contains these patches and
  checking overlay mount + persistence after first boot.
