#!/usr/bin/env bash
# Fills linux/packaging/flatpak/stage/ with what the manifest installs: the
# Flutter bundle (after bundle-libs.sh), plus the desktop entry, icons and
# metainfo named after the app id. Then:
#   flatpak-builder --user --force-clean --repo=repo build-dir \
#     linux/packaging/flatpak/org.arbeck03.rondo.yml
#   flatpak build-bundle repo Rondo.flatpak org.arbeck03.rondo
set -euo pipefail

BUNDLE_DIR="${1:?usage: stage.sh <bundle-dir> <version>}"
VERSION="${2:?}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGING_DIR="$(dirname "$SCRIPT_DIR")"
STAGE="$SCRIPT_DIR/stage"

rm -rf "$STAGE"
mkdir -p "$STAGE/bundle"
cp -a "$BUNDLE_DIR/." "$STAGE/bundle/"

sed -e '/^X-AppImage-Version=/d' \
  "$PACKAGING_DIR/org.arbeck03.rondo.desktop" > "$STAGE/org.arbeck03.rondo.desktop"
sed -e "s|@VERSION@|$VERSION|" -e "s|@DATE@|$(date -u +%Y-%m-%d)|" \
  "$PACKAGING_DIR/org.arbeck03.rondo.metainfo.xml" > "$STAGE/org.arbeck03.rondo.metainfo.xml"
cp "$PACKAGING_DIR/org.arbeck03.rondo.png" "$PACKAGING_DIR/org.arbeck03.rondo.svg" "$STAGE/"

cat > "$STAGE/rondo" <<'EOF'
#!/bin/sh
exec /app/lib/rondo/rondo "$@"
EOF
chmod 755 "$STAGE/rondo"

echo "Staged $(du -sh "$STAGE" | cut -f1) into $STAGE"
