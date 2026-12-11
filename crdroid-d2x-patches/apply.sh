#!/bin/bash
set -e
CRDROID_DIR="$HOME/crdroid"
PATCH_DIR="$(cd "$(dirname "$0")" && pwd)"
WITH_DEBUG=0
[ "${1:-}" = "--with-debug" ] && WITH_DEBUG=1

apply_one() {
  local repo="$1"
  local patch="$2"
  if git -C "$CRDROID_DIR/$repo" apply --reverse --check "$patch" 2>/dev/null; then
    echo "[skip] $repo ($(basename "$patch") already applied)"
  else
    git -C "$CRDROID_DIR/$repo" apply --check "$patch"
    git -C "$CRDROID_DIR/$repo" apply "$patch"
    echo "[ok]   $repo <- $(basename "$patch")"
  fi
}

mkdir -p "$CRDROID_DIR/.repo/local_manifests"
cp -f "$PATCH_DIR/d2x.xml" "$CRDROID_DIR/.repo/local_manifests/d2x.xml"
echo "[ok]   copied d2x.xml to .repo/local_manifests/"

apply_one device/samsung/exynos9820-common "$PATCH_DIR/required/device_samsung_exynos9820-common.patch"
apply_one packages/modules/Connectivity    "$PATCH_DIR/required/packages_modules_Connectivity.patch"
apply_one frameworks/native                "$PATCH_DIR/required/frameworks_native.patch"

if [ "$WITH_DEBUG" -eq 1 ]; then
  apply_one device/samsung/exynos9820-common "$PATCH_DIR/debug-only/device_samsung_exynos9820-common_usb_debug.patch"
  apply_one packages/modules/adb             "$PATCH_DIR/debug-only/packages_modules_adb_noauth.patch"
fi

echo "Done."
