#!/usr/bin/env bash
# VRM format add-on for Blender 5.3 (saturday06/VRM-Addon-for-Blender, pinned release), fetched
# from GitHub with its SHA-256 checked, into <lib-dir>/5.3/scripts/addons_core/io_scene_vrm, plus
# the startup script that enables it.
#
# Local patch for Baku 0.6.x: libbaku embeds Blender's Python, and Baku permits a Python
# operator only when its module file is under the system resources' scripts/startup or
# scripts/addons_core. The add-on therefore ships as a stock add-on rather than a user one,
# and a startup script enables it; its operators are then import_scene.vrm / export_scene.vrm,
# which read and write the VRM extension (humanoid, expressions, spring bones, meta) and MToon
# materials. Baku's bundled glTF add-on drops both on export.
#
# usage: tools/fetch-vrm-addon.sh <lib-dir>
#   <lib-dir> is the install prefix holding 5.3/scripts (BAKU_LIB_DIR, or an installed prefix's
#   lib directory for a release tree). Re-running replaces the add-on with the pinned copy.
set -euo pipefail

URL="https://github.com/saturday06/VRM-Addon-for-Blender/releases/download/v4.10.5/VRM_Addon_for_Blender-4_10_5.zip"
SHA256="f305700eac4d48340c2845cdcad18964335760e4df4171a8f734daa4502a9479"
ZIP_TOP="VRM_Addon_for_Blender-release"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

[ $# -eq 1 ] || { echo "usage: $0 <lib-dir>" >&2; exit 2; }
lib=$1
scripts="$lib/5.3/scripts"
[ -d "$scripts/addons_core" ] || { echo "vrm-addon: $scripts/addons_core not found; pass the lib dir of a Baku install" >&2; exit 1; }
command -v python3 >/dev/null 2>&1 || { echo "vrm-addon: python3 is needed to unpack the zip" >&2; exit 1; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

curl -fsSL --retry 3 -o "$tmp/vrm-addon.zip" "$URL"
echo "$SHA256  $tmp/vrm-addon.zip" | sha256sum -c --quiet -
python3 -m zipfile -e "$tmp/vrm-addon.zip" "$tmp/unpacked"
[ -f "$tmp/unpacked/$ZIP_TOP/__init__.py" ] || { echo "vrm-addon: unexpected zip layout" >&2; exit 1; }

dest="$scripts/addons_core/io_scene_vrm"
rm -rf "$dest"
mv "$tmp/unpacked/$ZIP_TOP" "$dest"
# Bytecode from the package is useless here (and may be from a different CPython); Blender writes
# its own on first import.
find "$dest" -name '__pycache__' -type d -prune -exec rm -rf {} +

cp -f "$HERE/vrm-addon/zz_vrm_enable.py" "$scripts/startup/zz_vrm_enable.py"
echo "VRM add-on 4.10.5 -> $dest"
echo "  startup enable -> $scripts/startup/zz_vrm_enable.py"
