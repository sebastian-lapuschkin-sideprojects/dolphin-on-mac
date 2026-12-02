#!/bin/bash
# Fast test build. Rebuilds Dolphin incrementally in Craft's existing build directory and swaps
# Dolphin's own binaries (and this repository's plugins) into the app from the newest full build.
# It skips Craft's packaging and the DMG, which take most of the time of scripts/build.sh.
# For testing only: releases always come from scripts/build.sh.
#
# Usage: scripts/quickbuild.sh [--install]
#   Result: build/quick/Dolphin.app, version <dolphin>-mac.<revision>-test
#   --install  also replaces /Applications/Dolphin.app (Dolphin must not be running)
# Needs a previous full build: build/Dolphin-*-mac.*-macOS-arm64.dmg, Craft's Dolphin build
# directory and the configured build/quicklook, build/filenamesearch and build/thumbnail directories.
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
CRAFT_ROOT="${CRAFT_ROOT:-$HOME/CraftRoot}"
export CRAFT_PYTHON_BIN="${CRAFT_PYTHON_BIN:-/opt/homebrew/bin/python3}"
INSTALL=no
[ "${1:-}" = "--install" ] && INSTALL=yes

set +eu
# shellcheck disable=SC1091
source "$CRAFT_ROOT/craft/craftenv.sh" >/dev/null
set -eu

WORK="$CRAFT_ROOT/build/kde/applications/dolphin/work"
BUILD="$WORK/build"
SRC="$(find "$WORK" -maxdepth 1 -type d -name 'dolphin-*' | head -1)"
if [ -z "$SRC" ] || [ ! -f "$BUILD/build.ninja" ]; then
    echo "No Craft build of Dolphin found in $WORK; run scripts/build.sh first." >&2
    exit 1
fi
VERSION="${SRC##*/dolphin-}"
REVISION="$(tr -d '[:space:]' < "$REPO/MAC_REVISION")"
RELEASE="$VERSION-mac.$(printf '%03d' "$REVISION")-test"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

# 1. Sources: the original archive plus the current patch, synced by content. Unchanged files
#    keep their time stamps, so ninja only recompiles what the patch really changed.
ARCHIVE="$(find "$CRAFT_ROOT/download" -name "dolphin-$VERSION.tar.*" ! -name '*.sha256' | head -1)"
tar -xf "$ARCHIVE" -C "$TMP"
/usr/bin/patch --ignore-whitespace -s -p1 -d "$TMP/dolphin-$VERSION" < "$REPO/patches/dolphin-macos.patch"
rsync -rc "$TMP/dolphin-$VERSION/" "$SRC/"

# 2. Incremental builds: Dolphin in Craft's build directory, and this repository's plugins.
cmake --build "$BUILD"
cmake --build "$REPO/build/quicklook"
cmake --build "$REPO/build/filenamesearch"
cmake --build "$REPO/build/thumbnail"

# 3. The app from the newest full build.
BASE_DMG="$(ls -t "$REPO"/build/Dolphin-*-mac.*-macOS-arm64.dmg | head -1)"
OUT_DIR="$REPO/build/quick"
APP="$OUT_DIR/Dolphin.app"
rm -rf "$OUT_DIR"
mkdir -p "$OUT_DIR" "$TMP/mnt"
hdiutil attach -nobrowse -readonly -noautoopen -mountpoint "$TMP/mnt" "$BASE_DMG" >/dev/null
ditto "$TMP/mnt/Dolphin.app" "$APP"
hdiutil detach "$TMP/mnt" -quiet

# 4. Swap in the new binaries and point their library references at the bundle, as
#    scripts/postprocess.sh does for the plugins.
swap() {  # <built file> <destination in the bundle> [install name for a library]
    local DEST="$APP/Contents/$2"
    mkdir -p "$(dirname "$DEST")"
    cp "$1" "$DEST"
    chmod u+w "$DEST"
    [ -n "${3:-}" ] && install_name_tool -id "@executable_path/../Frameworks/$3" "$DEST"
    otool -L "$DEST" | tail -n +2 | awk '{print $1}' | while read -r lib; do
        case "$lib" in
            /System/*|/usr/lib/*|@executable_path/*) continue ;;
            @rpath/*) name="${lib#@rpath/}" ;;
            */lib/*)  name="${lib##*/lib/}" ;;
            *)        name="$(basename "$lib")" ;;
        esac
        install_name_tool -change "$lib" "@executable_path/../Frameworks/$name" "$DEST" 2>/dev/null
    done
    otool -l "$DEST" | awk '/LC_RPATH/{getline; getline; print $2}' | while read -r rp; do
        install_name_tool -delete_rpath "$rp" "$DEST"
    done
    for lib in $(otool -L "$DEST" | tail -n +2 | awk '/@executable_path/{print $1}'); do
        [ -e "$APP/Contents/Frameworks/${lib#@executable_path/../Frameworks/}" ] || { echo "Missing in bundle: $lib ($2)" >&2; exit 1; }
    done
}
swap "$BUILD/bin/dolphin.app/Contents/MacOS/dolphin" "MacOS/dolphin"
swap "$BUILD/bin/libdolphinprivate.$VERSION.dylib" "Frameworks/libdolphinprivate.$VERSION.dylib" "libdolphinprivate.6.dylib"
swap "$BUILD/bin/libdolphinvcs.$VERSION.dylib" "Frameworks/libdolphinvcs.$VERSION.dylib" "libdolphinvcs.6.dylib"
swap "$BUILD/bin/dolphinpart.so" "PlugIns/kf6/parts/dolphinpart.so"
swap "$BUILD/bin/kcm_dolphingeneral.so" "PlugIns/dolphin/kcms/kcm_dolphingeneral.so"
swap "$BUILD/bin/kcm_dolphinviewmodes.so" "PlugIns/dolphin/kcms/kcm_dolphinviewmodes.so"
for plugin in "$BUILD"/bin/kf6/kfileitemaction/*.so; do
    swap "$plugin" "PlugIns/kf6/kfileitemaction/$(basename "$plugin")"
done
swap "$REPO/build/quicklook/bin/kf6/thumbcreator/quicklookthumbnail.so" "MacOS/kf6/thumbcreator/quicklookthumbnail.so"
swap "$REPO/build/filenamesearch/bin/kf6/kio/kio_filenamesearch.so" "PlugIns/kf6/kio/kio_filenamesearch.so"
swap "$REPO/build/thumbnail/bin/kf6/kio/thumbnail.so" "PlugIns/kf6/kio/thumbnail.so"
cp "$REPO/filenamesearch-worker/kio-filenamesearch-grep" "$APP/Contents/Resources/kio_filenamesearch/kio-filenamesearch-grep"
chmod 755 "$APP/Contents/Resources/kio_filenamesearch/kio-filenamesearch-grep"

# 5. Mark it as a test build, sign it ad hoc, and keep LaunchServices from registering this copy:
#    several bundles with the identifier org.kde.dolphin confuse the macOS privacy prompts.
/usr/libexec/PlistBuddy -c "Set :CFBundleLongVersionString $RELEASE" "$APP/Contents/Info.plist"
codesign --force --deep --sign - "$APP"
codesign --verify --deep "$APP"
LSREGISTER=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
"$LSREGISTER" -u "$APP" 2>/dev/null || true
echo "Built $APP ($RELEASE, based on $(basename "$BASE_DMG"))"

if [ "$INSTALL" = yes ]; then
    if pgrep -f '/Applications/Dolphin.app/Contents/MacOS/' >/dev/null; then
        echo "Dolphin is running; quit it with Cmd+Q and install again." >&2
        exit 1
    fi
    rm -rf /Applications/Dolphin.app
    ditto "$APP" /Applications/Dolphin.app
    "$LSREGISTER" -f /Applications/Dolphin.app
    echo "Installed /Applications/Dolphin.app ($RELEASE)"
fi
