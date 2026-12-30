#!/bin/sh
# Build BlooClean.appimage (Linux x86_64).
#
# Prereqs: Blood toolchain on PATH (or ~/.blood/bin), clang on PATH.
# linuxdeploy + appimagetool are downloaded on demand into
# packaging/appimage/tools/ (override with LINUXDEPLOY / APPIMAGETOOL env).
set -eu
cd "$(dirname "$0")/../.."
ROOT=$PWD
export PATH="$HOME/.blood/bin:$PATH"

command -v blood >/dev/null || { echo "error: blood not found (install: curl -fsSL https://blood-lang.org/install.sh | sh)" >&2; exit 1; }
command -v clang >/dev/null || { echo "error: clang not found on PATH (Blood native link requires it)" >&2; exit 1; }

# Per pkg/ui/README.md (Linux): ui.run needs wgpu-native v29; without it
# the binary exits 2. Use the documented BLOOD_CC wrapper (./wgpu-clang,
# prefix $HOME/.local/wgpu-native) when wgpu-native is installed there.
WGPU_LIB=""
if [ -f "$HOME/.local/wgpu-native/lib/libwgpu_native.so" ]; then
  WGPU_LIB="$HOME/.local/wgpu-native/lib/libwgpu_native.so"
  chmod +x "$ROOT/wgpu-clang"
  export BLOOD_CC="$ROOT/wgpu-clang"
  echo "==> wgpu-native found in ~/.local/wgpu-native (BLOOD_CC=$BLOOD_CC)"
else
  echo "warning: wgpu-native v29 not in ~/.local/wgpu-native; binary will exit 2 on launch" >&2
fi

echo "==> blood pkg update"
blood pkg update
echo "==> blood build"
blood build -o build/BlooClean

APPDIR="${TMPDIR:-/tmp}/bloclean-AppDir"  # outside repo: Blood refuses to scan AppDir symlinks
rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/share/applications" "$APPDIR/usr/share/icons/hicolor/256x256/apps"
cp build/BlooClean "$APPDIR/usr/bin/BlooClean"
chmod +x "$APPDIR/usr/bin/BlooClean"
cp packaging/appimage/bloclean.desktop "$APPDIR/usr/share/applications/bloclean.desktop"
cp packaging/appimage/bloclean.png "$APPDIR/usr/share/icons/hicolor/256x256/apps/bloclean.png"
cp packaging/appimage/bloclean.png "$APPDIR/bloclean.png"
ln -sf bloclean.png "$APPDIR/.DirIcon"
ln -sf usr/share/applications/bloclean.desktop "$APPDIR/bloclean.desktop"

TOOLS="$ROOT/packaging/appimage/tools"
mkdir -p "$TOOLS"
get_tool() { # $1=dest $2=url
  [ -x "$1" ] || { echo "==> downloading $(basename "$1")"; wget -q "$2" -O "$1"; chmod +x "$1"; }
}
LINUXDEPLOY=${LINUXDEPLOY:-$TOOLS/linuxdeploy-x86_64.AppImage}
APPIMAGETOOL=${APPIMAGETOOL:-$TOOLS/appimagetool-x86_64.AppImage}
get_tool "$LINUXDEPLOY" https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage
get_tool "$APPIMAGETOOL" https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage

# linuxdeploy/appimagetool are themselves AppImages: extract-and-run avoids FUSE.
run_tool() { # $1=tool $2..=args
  _t=$1; shift
  if "$_t" --appimage-help >/dev/null 2>&1; then "$_t" "$@";
  else
    _d=$(mktemp -d)
    (cd "$_d" && "$_t" --appimage-extract >/dev/null 2>&1)
    "$_d/squashfs-root/AppRun" "$@"; _rc=$?
    rm -rf "$_d"; exit $_rc
  fi
}

chmod -R a+rX "$APPDIR"  # AppImages must be world-readable/executable

echo "==> linuxdeploy: bundling shared libraries"
set -- --appdir "$APPDIR" \
  --executable "$APPDIR/usr/bin/BlooClean" \
  --desktop-file "$APPDIR/usr/share/applications/bloclean.desktop" \
  --icon-file "$APPDIR/usr/share/icons/hicolor/256x256/apps/bloclean.png"
[ -n "$WGPU_LIB" ] && set -- "$@" --library "$WGPU_LIB"
run_tool "$LINUXDEPLOY" "$@" \
  --library /usr/lib/x86_64-linux-gnu/libwayland-client.so.0 \
  --library /usr/lib/x86_64-linux-gnu/libxkbcommon.so.0 \
  --library /usr/lib/x86_64-linux-gnu/libxcb.so.1 \
  --library /usr/lib/x86_64-linux-gnu/libharfbuzz.so.0 \
  --library /usr/lib/x86_64-linux-gnu/libfreetype.so.6 \
  --library /usr/lib/x86_64-linux-gnu/libfontconfig.so.1 \
  --library /usr/lib/x86_64-linux-gnu/libffi.so.8 \
  --output appimage

# linuxdeploy --output appimage leaves the file (or appimagetool does the final pack)
if [ ! -f BlooClean*.AppImage ]; then
  echo "==> appimagetool: packing"
  ARCH=x86_64 run_tool "$APPIMAGETOOL" "$APPDIR" "$ROOT/BlooClean-x86_64.AppImage"
fi
ls -lh BlooClean*.AppImage packaging/appimage/*.AppImage 2>/dev/null || true
echo "Done."
