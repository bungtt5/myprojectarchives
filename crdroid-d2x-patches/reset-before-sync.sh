#!/bin/bash
set -e
CRDROID_DIR="${1:-$HOME/crdroid}"

for dir in \
  device/samsung/exynos9820-common \
  packages/modules/Connectivity \
  packages/modules/adb \
  frameworks/native
do
  echo "Resetting $dir..."
  git -C "$CRDROID_DIR/$dir" checkout -- .
done

echo "All patched repos reset. Safe to run repo sync."
