#!/bin/bash
# Turns the DMG produced by `craft --package dolphin` into the shareable DMG:
#   1. copies kioworker to where KIO looks for it (Contents/MacOS),
#   2. fills in the empty bundle metadata in Info.plist,
#   3. adds the Quick Look thumbnailer and the filenamesearch KIO worker (with its helper
#      script and ripgrep), replaces the thumbnail KIO worker with this repository's build, and
#      rewrites their library paths,
#   4. re-signs the bundle ad hoc and builds a compressed (ULMO) DMG.
#
# Usage: postprocess.sh <craft.dmg> <quicklookthumbnail.so> <kio_filenamesearch.so> \
#                       <kio-filenamesearch-grep> <ripgrep-release-dir> <thumbnail.so> <output.dmg> \
#                       <dolphin-version> <mac-revision>
#        e.g. ... 26.08.3 12  ->  release version 26.08.3-mac.012, bundle version 26.08.3.12
set -euo pipefail

CRAFT_DMG="$1"
PLUGIN_SO="$2"
SEARCH_SO="$3"
SEARCH_GREP="$4"
RG_RELEASE="$5"
THUMB_SO="$6"
OUT_DMG="$7"
VERSION="$8"
REVISION="$9"
RELEASE="$VERSION-mac.$(printf '%03d' "$REVISION")"   # three digits, see build.sh

[ -e "$OUT_DMG" ] && { echo "Refusing to overwrite existing $OUT_DMG" >&2; exit 1; }

WORK="$(mktemp -d)"
MOUNT="$(mktemp -d)"
cleanup() { hdiutil detach "$MOUNT" -quiet 2>/dev/null || true; rm -rf "$WORK" "$MOUNT"; }
trap cleanup EXIT

hdiutil attach -nobrowse -readonly -noautoopen -mountpoint "$MOUNT" "$CRAFT_DMG" >/dev/null
SRC_APP="$(find "$MOUNT" -maxdepth 1 -iname 'dolphin.app' | head -1)"
APP="$WORK/Dolphin.app"
ditto "$SRC_APP" "$APP"
hdiutil detach "$MOUNT" -quiet

# 1. kioworker: KIO searches Contents/MacOS, Craft installs it to Contents/MacOS/kf6.
cp -p "$APP/Contents/MacOS/kf6/kioworker" "$APP/Contents/MacOS/kioworker"

# 2. Bundle metadata (Craft leaves identifier, name and version empty).
PLIST="$APP/Contents/Info.plist"
for kv in "CFBundleIdentifier:org.kde.dolphin" "CFBundleName:Dolphin" \
          "CFBundleShortVersionString:$VERSION" "CFBundleVersion:$VERSION.$REVISION" \
          "CFBundleLongVersionString:$RELEASE" \
          "CFBundleGetInfoString:Dolphin $RELEASE (KDE Dolphin $VERSION, built with KDE Craft)"; do
    /usr/libexec/PlistBuddy -c "Set :${kv%%:*} ${kv#*:}" "$PLIST"
done
/usr/libexec/PlistBuddy -c "Add :CFBundleDisplayName string Dolphin" "$PLIST" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :NSHighResolutionCapable bool true" "$PLIST" 2>/dev/null || true
# Texts macOS shows when Dolphin first opens a protected folder or drive.
for kv in "NSDesktopFolderUsageDescription:Dolphin shows and manages the files in your Desktop folder." \
          "NSDocumentsFolderUsageDescription:Dolphin shows and manages the files in your Documents folder." \
          "NSDownloadsFolderUsageDescription:Dolphin shows and manages the files in your Downloads folder." \
          "NSRemovableVolumesUsageDescription:Dolphin shows and manages the files on removable drives." \
          "NSNetworkVolumesUsageDescription:Dolphin shows and manages the files on network drives."; do
    /usr/libexec/PlistBuddy -c "Delete :${kv%%:*}" "$PLIST" 2>/dev/null || true
    /usr/libexec/PlistBuddy -c "Add :${kv%%:*} string ${kv#*:}" "$PLIST"
done

# 3. Quick Look thumbnailer. KIO assigns each MIME type to the first plugin it finds, and
#    Contents/MacOS is searched before Contents/PlugIns. Installing it there lets it win over
#    opendocumentthumbnail for Microsoft Office files (that plugin only reads embedded thumbnails).
#    Then every non-system library is pointed at the bundle's Frameworks folder.
add_plugin() {  # <source .so> <destination in the bundle>
local DEST="$2"
mkdir -p "$(dirname "$DEST")"
cp "$1" "$DEST"
otool -L "$DEST" | tail -n +2 | awk '{print $1}' | while read -r lib; do
    case "$lib" in
        /System/*|/usr/lib/*) continue ;;
        @rpath/*) name="${lib#@rpath/}" ;;        # e.g. QtGui.framework/Versions/A/QtGui
        */lib/*)  name="${lib##*/lib/}" ;;        # e.g. libKF6KIOGui.6.dylib
        *)        name="$(basename "$lib")" ;;
    esac
    install_name_tool -change "$lib" "@executable_path/../Frameworks/$name" "$DEST"
done
otool -l "$DEST" | awk '/LC_RPATH/{getline; getline; print $2}' | while read -r rp; do
    install_name_tool -delete_rpath "$rp" "$DEST"
done
if otool -L "$DEST" | tail -n +2 | grep -vE '^\s*(/System/|/usr/lib/|@executable_path/\.\./Frameworks/)'; then
    echo "Unresolved library paths in $DEST" >&2; exit 1
fi
for lib in $(otool -L "$DEST" | awk '/@executable_path/{print $1}'); do
    [ -e "$APP/Contents/Frameworks/${lib#@executable_path/../Frameworks/}" ] || { echo "Missing in bundle: $lib" >&2; exit 1; }
done
}
add_plugin "$PLUGIN_SO" "$APP/Contents/MacOS/kf6/thumbcreator/quicklookthumbnail.so"

# 3a. thumbnail KIO worker: the same kio-extras source, but it sets up the bundled Breeze icons, which
#     folder previews need (see thumbnail-worker/). It replaces the worker from Craft's package.
[ -e "$APP/Contents/PlugIns/kf6/kio/thumbnail.so" ] || { echo "Craft's thumbnail worker not found" >&2; exit 1; }
add_plugin "$THUMB_SO" "$APP/Contents/PlugIns/kf6/kio/thumbnail.so"

# 3b. filenamesearch KIO worker for Dolphin's search bar (kio-extras skips it on macOS). Its
#     content search runs a helper script, which KIO finds under GenericDataLocation, i.e. in
#     Contents/Resources; the macOS version of the script falls back to Spotlight.
add_plugin "$SEARCH_SO" "$APP/Contents/PlugIns/kf6/kio/kio_filenamesearch.so"
mkdir -p "$APP/Contents/Resources/kio_filenamesearch"
cp "$SEARCH_GREP" "$APP/Contents/Resources/kio_filenamesearch/kio-filenamesearch-grep"
chmod 755 "$APP/Contents/Resources/kio_filenamesearch/kio-filenamesearch-grep"

# 3c. ripgrep, which the helper script looks for in Contents/MacOS. The official build only
#     links system libraries; its licence files go to Contents/Resources/ripgrep.
cp "$RG_RELEASE/rg" "$APP/Contents/MacOS/rg"
chmod 755 "$APP/Contents/MacOS/rg"
if otool -L "$APP/Contents/MacOS/rg" | tail -n +2 | grep -vE '^\s*(/System/|/usr/lib/)'; then
    echo "ripgrep links non-system libraries" >&2; exit 1
fi
mkdir -p "$APP/Contents/Resources/ripgrep"
cp "$RG_RELEASE/COPYING" "$RG_RELEASE/LICENSE-MIT" "$RG_RELEASE/UNLICENSE" "$APP/Contents/Resources/ripgrep/"

# 4. Ad-hoc signature and compressed DMG with an Applications link.
codesign --force --deep --sign - "$APP"
codesign --verify --deep "$APP"
ln -s /Applications "$WORK/Applications"
hdiutil create -volname "Dolphin $RELEASE" -srcfolder "$WORK" -format ULMO "$OUT_DMG" >/dev/null
( cd "$(dirname "$OUT_DMG")" && shasum -a 256 "$(basename "$OUT_DMG")" > "$(basename "$OUT_DMG").sha256" )
echo "Created $OUT_DMG"
