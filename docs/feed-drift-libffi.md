# Feed drift: pinned tree missing libffi (2026-12-05)

## Symptom

CI run for `47370976427` (default profile) failed in the package dependency
check:

```
Package glib2-gobject is missing dependencies for the following libraries:
libffi.so.8
WARNING: Makefile 'package/feeds/packages/glib2/Makefile' has a dependency
on 'libffi', which does not exist
```

## Root cause

- The source tree is pinned at ImmortalWrt `4cafb73e88...`. A full-tree
  `git grep libffi` on that commit returns zero hits: the pinned tree has no
  `package/libs/libffi`.
- The feeds are cloned at branch heads (not pinned). The current feed
  `glib2 2.88.1` (pulled in by `bluez`, which is in the base config) now
  hard-depends on `+libffi`.
- kconfig drops the non-existent dependency with a warning, the build links
  glib2 against a toolchain-internal `libffi.so.8`, and the ipkg dependency
  checker then rejects the package because no built package provides it.

## Fix

Vendor the current upstream `package/libs/libffi` (libffi 3.8.0, Makefile +
22 upstream patches, all size-verified against GitHub blob API) into this
repository under `packages/libs/libffi/`. `scripts/apply-patches.sh` copies
`packages/` into the source tree's `package/` before building, for every
patch mode.

This is the same pattern as patches 002/006/015: the repo carries exactly the
delta the pinned tree needs, and the delta is version-controlled here.

## Note on feeds

Feeds are currently unpinned (`src-git` branch heads). Any feed package bump
can reintroduce this class of failure. If reproducibility matters more than
feed freshness, pin feeds to worktree hashes in `configs/feeds.conf`.
