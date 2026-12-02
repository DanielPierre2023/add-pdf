#!/usr/bin/env bash
# Regenerate every derived icon from the committed sources in assets/app-icon (512-unit full-bleed
# tiles, rx=110):
#   add-pdf.svg           the ADD brand mark with this app's label (PDF) under the gold bar; used
#                         for every size from 32 px up and as the scalable Linux icon
#   add-pdf-small.svg     the plain ADD mark without a label, for 16-24 px, where a label is
#                         unreadable
#   add-pdf-document.svg  the Windows PDF file icon (resource 2 in add-pdf.exe)
# assets/app-icon/README.md says how the label was drawn.
#
# Needs: rsvg-convert (librsvg: apt install librsvg2-bin / brew install librsvg), the renderer the
# other ADD apps' icons and ADD Launcher's copies were made with, and python3 (stdlib only).
# On macOS, iconutil writes the .icns; elsewhere python3 does. The outputs are
# committed, so building and packaging never need these tools. After running it, update the
# sha256 values in ATTRIBUTION.toml, then `cargo xtask assets --write`.
#
#   packaging/icons.sh
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIR="$ROOT/assets/app-icon"
SVG="$DIR/add-pdf.svg"
SMALL="$DIR/add-pdf-small.svg"
ID="com.addindividualsolutions.add-pdf"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

command -v rsvg-convert >/dev/null || { echo "error: rsvg-convert not found (apt install librsvg2-bin / brew install librsvg)" >&2; exit 1; }

# macOS icons follow Apple's grid: the tile body is 824 of 1024 px with a transparent margin, so
# the Dock shows it at the same size as other apps. 512 * 1024 / 824 = 636.27 units, margin 62.14.
mac() { sed 's/viewBox="0 0 512 512"/viewBox="-62.14 -62.14 636.27 636.27"/' "$1" >"$2"
  grep -q 'viewBox="-62.14' "$2" || { echo "error: unexpected viewBox in $1" >&2; exit 1; }; }
MAC="$TMP/mac.svg"; MAC_SMALL="$TMP/mac-small.svg"; mac "$SVG" "$MAC"; mac "$SMALL" "$MAC_SMALL"

render() { local input="$1" size="$2" output="$3"; rsvg-convert -w "$size" -h "$size" "$input" -o "$output" </dev/null; }
# The labelled source from 32 px up, the plain mark below.
pick() { if [ "$2" -le 24 ]; then echo "$3"; else echo "$1"; fi; }

# 1024 px PNG on Apple's grid: the runtime Dock icon on macOS (apps/add-pdf/src/main.rs).
render "$MAC" 1024 "$DIR/add-pdf-1024.png"

# Linux hicolor theme (full bleed; hicolor/256x256 is also the runtime icon on Windows and Linux,
# hicolor/128x128 the framework's About and window icon).
for s in 16 24 32 48 64 128 256 512; do
  mkdir -p "$DIR/hicolor/${s}x${s}/apps"
  render "$(pick "$SVG" "$s" "$SMALL")" "$s" "$DIR/hicolor/${s}x${s}/apps/$ID.png"
done
mkdir -p "$DIR/hicolor/scalable/apps"
cp "$SVG" "$DIR/hicolor/scalable/apps/$ID.svg"

# Windows .ico: PNG-compressed entries, 16-256 px. The document icon has its own resource
# in add-pdf.exe; the app icon remains the first/default icon.
for name in add-pdf add-pdf-document; do
  ICO_PNGS=()
  for s in 16 20 24 32 40 48 64 128 256; do
    if [ "$name" = add-pdf ]; then src="$(pick "$SVG" "$s" "$SMALL")"; else src="$DIR/$name.svg"; fi
    render "$src" "$s" "$TMP/$name-$s.png"
    ICO_PNGS+=("$TMP/$name-$s.png")
  done
  python3 - "$DIR/$name.ico" "${ICO_PNGS[@]}" <<'PY'
import struct, sys
out, pngs = sys.argv[1], sys.argv[2:]
blobs = [open(p, "rb").read() for p in pngs]
head = struct.pack("<HHH", 0, 1, len(blobs))
entries, data, offset = b"", b"", 6 + 16 * len(blobs)
for b in blobs:
    w, h = struct.unpack(">II", b[16:24])  # IHDR
    entries += struct.pack("<BBBBHHII", w % 256, h % 256, 0, 0, 1, 32, len(b), offset)
    data += b
    offset += len(b)
open(out, "wb").write(head + entries + data)
PY
done

# macOS .icns (16-1024 px, on Apple's grid).
SET="$TMP/add-pdf.iconset"
mkdir -p "$SET"
for s in 16 32 128 256 512; do
  render "$(pick "$MAC" "$s" "$MAC_SMALL")" "$s" "$SET/icon_${s}x${s}.png"
  render "$(pick "$MAC" $((s * 2)) "$MAC_SMALL")" $((s * 2)) "$SET/icon_${s}x${s}@2x.png"
done
if command -v iconutil >/dev/null; then
  iconutil -c icns -o "$DIR/add-pdf.icns" "$SET"
else
  python3 - "$DIR/add-pdf.icns" "$SET" <<'PY'
import struct, sys
from pathlib import Path
# ICNS entries holding PNG data, one per pixel size (Apple's OSType for each).
out, folder = sys.argv[1], Path(sys.argv[2])
types = [("icp4", "icon_16x16.png"), ("icp5", "icon_32x32.png"), ("icp6", "icon_32x32@2x.png"),
         ("ic07", "icon_128x128.png"), ("ic08", "icon_256x256.png"), ("ic09", "icon_512x512.png"),
         ("ic10", "icon_512x512@2x.png"), ("ic11", "icon_16x16@2x.png"), ("ic12", "icon_32x32@2x.png"),
         ("ic13", "icon_128x128@2x.png"), ("ic14", "icon_256x256@2x.png")]
body = b"".join(t.encode() + struct.pack(">I", 8 + len(d)) + d for t, d in ((t, (folder / f).read_bytes()) for t, f in types))
open(out, "wb").write(b"icns" + struct.pack(">I", 8 + len(body)) + body)
PY
fi
echo "icons written to $DIR"
