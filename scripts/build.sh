#!/bin/bash
# Builds the Dolphin DMG end to end, assuming KDE Craft is already bootstrapped
# (see README, "Build recipe", steps 1 and 2).
#
# Usage: scripts/build.sh            (output: build/Dolphin-<version>-mac.<revision>-macOS-arm64.dmg)
# Env:   CRAFT_ROOT        default ~/CraftRoot
#        CRAFT_PYTHON_BIN  default /opt/homebrew/bin/python3 (Craft needs Python >= 3.11)
set -euo pipefail

REPO="$(cd "$(dirname "$0")/.." && pwd)"
CRAFT_ROOT="${CRAFT_ROOT:-$HOME/CraftRoot}"
export CRAFT_PYTHON_BIN="${CRAFT_PYTHON_BIN:-/opt/homebrew/bin/python3}"

# craftenv.sh is written for bash; sourced from zsh it fails and closes the shell.
# It also reads unset variables such as PS1, hence the temporary `set +eu`.
set +eu
# shellcheck disable=SC1091
source "$CRAFT_ROOT/craft/craftenv.sh"
set -eu

# Adjust Craft's Dolphin blueprint: bundle Konsole (konsolepart for the F4 terminal) and apply
# patches/dolphin-macos.patch to the Dolphin sources (information panel without Baloo,
# color scheme applied before the first window).
BLUEPRINTS="$CRAFT_ROOT/etc/blueprints/locations/craft-blueprints-kde"
cp "$REPO/patches/dolphin-macos.patch" "$BLUEPRINTS/kde/applications/dolphin/"
PATCH="$REPO/patches/craft-blueprint-dolphin.patch"
if git -C "$BLUEPRINTS" apply --check "$PATCH" 2>/dev/null; then
    git -C "$BLUEPRINTS" apply "$PATCH"
elif ! git -C "$BLUEPRINTS" apply --reverse --check "$PATCH" 2>/dev/null; then
    echo "Blueprint patch neither applies nor is already applied; check $PATCH" >&2
    exit 1
fi

craft konsole
# -i rebuilds Dolphin even if an unpatched build is already installed.
craft -i dolphin
craft --package dolphin

CRAFT_DMG="$(ls -t "$CRAFT_ROOT"/tmp/dolphin-*-macos-clang-arm64.dmg | head -1)"
VERSION="$(basename "$CRAFT_DMG" | sed -E 's/^dolphin-([0-9.]+)-macos.*/\1/')"

# Configure from scratch; a stale CMake cache (e.g. after moving the repo) would abort the build.
rm -rf "$REPO/build/quicklook"
cmake -S "$REPO/quicklook-thumbnailer" -B "$REPO/build/quicklook" -G Ninja \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$CRAFT_ROOT" \
      -DCMAKE_OSX_DEPLOYMENT_TARGET=14.4 -DBUILD_TESTING=OFF
cmake --build "$REPO/build/quicklook" --clean-first

# The filenamesearch KIO worker (search bar), which kio-extras does not build for macOS.
rm -rf "$REPO/build/filenamesearch"
cmake -S "$REPO/filenamesearch-worker" -B "$REPO/build/filenamesearch" -G Ninja \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$CRAFT_ROOT" \
      -DCMAKE_OSX_DEPLOYMENT_TARGET=14.4 -DBUILD_TESTING=OFF
cmake --build "$REPO/build/filenamesearch" --clean-first

# The thumbnail KIO worker, rebuilt from kio-extras with the icon theme set up (folder previews).
rm -rf "$REPO/build/thumbnail"
cmake -S "$REPO/thumbnail-worker" -B "$REPO/build/thumbnail" -G Ninja \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$CRAFT_ROOT" \
      -DCMAKE_OSX_DEPLOYMENT_TARGET=14.4 -DBUILD_TESTING=OFF
cmake --build "$REPO/build/thumbnail" --clean-first

# ripgrep for the search in file contents: the official arm64 release, pinned by version and
# SHA-256, bundled as Contents/MacOS/rg (MIT or Unlicense). Downloaded once into build/ripgrep.
RG_VERSION=16.0.0
RG_SHA256=5a145656d5067144001bfce6648767fd3254599aa736f1ffdb7fb907760b8ca1
RG_NAME="ripgrep-$RG_VERSION-aarch64-apple-darwin"
RG_DIR="$REPO/build/ripgrep"
mkdir -p "$RG_DIR"
if ! echo "$RG_SHA256  $RG_DIR/$RG_NAME.tar.gz" | shasum -a 256 -c - >/dev/null 2>&1; then
    curl -fsSL -o "$RG_DIR/$RG_NAME.tar.gz" \
        "https://github.com/BurntSushi/ripgrep/releases/download/$RG_VERSION/$RG_NAME.tar.gz"
    echo "$RG_SHA256  $RG_DIR/$RG_NAME.tar.gz" | shasum -a 256 -c -
fi
rm -rf "$RG_DIR/$RG_NAME"
tar -xzf "$RG_DIR/$RG_NAME.tar.gz" -C "$RG_DIR"

# Release version = Dolphin version + our own revision (MAC_REVISION) with three digits, e.g.
# 26.08.3-mac.012; GitHub sorts release tags alphabetically, so the digits keep them in order.
# Reset MAC_REVISION to 1 when moving to a new Dolphin version.
REVISION="$(tr -d '[:space:]' < "$REPO/MAC_REVISION")"
OUT="$REPO/build/Dolphin-$VERSION-mac.$(printf '%03d' "$REVISION")-macOS-arm64.dmg"
rm -f "$OUT" "$OUT.sha256"
"$REPO/scripts/postprocess.sh" "$CRAFT_DMG" \
    "$REPO/build/quicklook/bin/kf6/thumbcreator/quicklookthumbnail.so" \
    "$REPO/build/filenamesearch/bin/kf6/kio/kio_filenamesearch.so" \
    "$REPO/filenamesearch-worker/kio-filenamesearch-grep" \
    "$RG_DIR/$RG_NAME" \
    "$REPO/build/thumbnail/bin/kf6/kio/thumbnail.so" \
    "$OUT" "$VERSION" "$REVISION"

# macOS registers every app bundle it sees with LaunchServices. Craft's intermediate dolphin.app
# copies share the bundle identifier org.kde.dolphin with the installed app, which confused the
# privacy prompts (they showed the name of another copy). Unregister them again.
LSREGISTER=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
find "$CRAFT_ROOT" -maxdepth 8 -type d -iname 'dolphin.app' -prune 2>/dev/null | while read -r bundle; do
    "$LSREGISTER" -u "$bundle" 2>/dev/null || true
done
