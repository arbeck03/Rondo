#!/usr/bin/env bash
# Builds Rondo-x86_64.AppImage from a finished `flutter build linux` bundle:
#   linux/packaging/bundle-libs.sh build/linux/x64/release/bundle
#   linux/packaging/make-appimage.sh build/linux/x64/release/bundle Rondo-x86_64.AppImage 1.2.0
set -euo pipefail

BUNDLE_DIR="${1:?usage: make-appimage.sh <bundle-dir> <output-appimage> <version>}"
OUT="${2:?}"
VERSION="${3:?}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

APPDIR="$WORK/AppDir"
mkdir -p "$APPDIR"
cp -a "$BUNDLE_DIR/." "$APPDIR/"

install -m755 "$SCRIPT_DIR/AppRun" "$APPDIR/AppRun"
sed "s|@VERSION@|$VERSION|" "$SCRIPT_DIR/org.arbeck03.rondo.desktop" \
  > "$APPDIR/org.arbeck03.rondo.desktop"
install -m644 "$SCRIPT_DIR/org.arbeck03.rondo.png" "$APPDIR/org.arbeck03.rondo.png"
ln -sf org.arbeck03.rondo.png "$APPDIR/.DirIcon"

# AppStream wants the launchable and the icon at their usual paths too.
install -Dm644 "$APPDIR/org.arbeck03.rondo.desktop" \
  "$APPDIR/usr/share/applications/org.arbeck03.rondo.desktop"
install -Dm644 "$SCRIPT_DIR/org.arbeck03.rondo.png" \
  "$APPDIR/usr/share/icons/hicolor/256x256/apps/org.arbeck03.rondo.png"

mkdir -p "$APPDIR/usr/share/metainfo"
sed -e "s|@VERSION@|$VERSION|" -e "s|@DATE@|$(date -u +%Y-%m-%d)|" \
  "$SCRIPT_DIR/org.arbeck03.rondo.metainfo.xml" \
  > "$APPDIR/usr/share/metainfo/org.arbeck03.rondo.appdata.xml"

# appimagetool is itself an AppImage, so it has to match the host arch.
case "$(uname -m)" in
  x86_64)  TOOL_ARCH=x86_64 ;;
  aarch64) TOOL_ARCH=aarch64 ;;
  *) echo "error: unsupported architecture $(uname -m)" >&2; exit 1 ;;
esac

APPIMAGETOOL="$WORK/appimagetool.AppImage"
curl -fsSL -o "$APPIMAGETOOL" \
  "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-${TOOL_ARCH}.AppImage"
chmod +x "$APPIMAGETOOL"

# --appimage-extract-and-run avoids needing FUSE, which CI runners lack.
# On a failure in CI, the tool's output goes into an annotation, which can be
# read without signing in.
if ! ARCH="$TOOL_ARCH" "$APPIMAGETOOL" --appimage-extract-and-run "$APPDIR" "$OUT" \
  > "$WORK/tool.log" 2>&1; then
  cat "$WORK/tool.log"
  if [ -n "${GITHUB_ACTIONS:-}" ]; then
    lines=$(grep -vE '^\s*$' "$WORK/tool.log" | tail -n 25 \
      | awk '{ gsub(/%/, "%25"); printf "%s%%0A", substr($0, 1, 300) }')
    echo "::error title=appimagetool::${lines}"
  fi
  exit 1
fi
cat "$WORK/tool.log"
