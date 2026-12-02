# ADD PDF app icon

<img src="add-pdf.svg" alt="ADD PDF app icon: the ADD mark with the PDF label" width="128">

The ADD brand mark for ADD PDF, made by ADD Individual Solutions Ltd: the letters "ADD" in white
over a gold bar, on a rounded navy tile, in the ADD brand colours (navy `#0504AA`, gold `#E8A731`
fading to `#C48A18`), with the app's own label, **PDF**, in gold capitals under the bar so the ADD
apps can be told apart in ADD Launcher. Every ADD app uses the same mark with its own label. It
replaces PdfCraft's lion icon, which is not part of this fork.

The letters ("ADD" and the label) are outlines of glyphs from **Fraunces** ExtraBold (800), converted
to paths so no font is embedded or needed at runtime. Fraunces is Copyright 2020 The Fraunces Project
Authors (github.com/undercasetype/Fraunces) and licensed under the SIL Open Font License 1.1, which
allows its glyphs to be used in artwork such as logos and icons. The icon itself is covered by the
repository's MIT OR Apache-2.0 license ([LICENSE.txt](LICENSE.txt)); the ADD name and mark are ADD
Individual Solutions Ltd's.

## Label

The label is drawn from Fraunces ExtraBold outlines (overlaps removed with fontTools), cap height
46 units, letter spacing 0.14 em, baseline at y = 374, centred on the letters' advance widths, at
most 300 units wide (longer labels shrink to fit; PDF is 160), fill `#E8A731`. The mark ("ADD" and
the bar) is moved up 44 units so the whole group stays centred on the tile. Geometry on the 512
grid: corner radius 110, "ADD" 70 % of the width. At 16–24 px a label is unreadable, so those sizes
use the plain mark. The 128 px render is the one ADD Launcher shows for ADD PDF.

## Files

| File | What it is |
|---|---|
| `add-pdf.svg` | the master SVG with the PDF label (512 grid); every size from 32 px up is rendered from it; also the in-app mark (About, Home) |
| `add-pdf-small.svg` | the plain ADD mark without a label, rendered for the 16–24 px sizes |
| `add-pdf-1024.png` | 1024 px on Apple's grid (tile body 824 of 1024 px); also the runtime Dock icon on macOS |
| `add-pdf.icns` | macOS icon (16–1024 px, on Apple's grid) |
| `add-pdf.ico` | Windows icon (16–256 px), embedded in `add-pdf.exe` by `apps/add-pdf/build.rs` |
| `add-pdf-document.svg` | Windows PDF file icon master: a Lucide document outline, red badge and outlined PDF lettering; no font dependency |
| `add-pdf-document.ico` | Windows PDF file icon (16–256 px), embedded as resource 2 in `add-pdf.exe` |
| `hicolor/<n>x<n>/apps/com.addindividualsolutions.add-pdf.png` | Linux hicolor theme, 16–512 px; the 256 px one is the runtime icon on Windows and Linux |
| `hicolor/scalable/apps/com.addindividualsolutions.add-pdf.svg` | Linux scalable icon (copy of the master) |

Where it shows: `apps/add-pdf/src/main.rs` sets the window icon (Dock, taskbar, Alt-Tab, launcher) and the
Wayland app id `com.addindividualsolutions.add-pdf`; `packaging/linux/com.addindividualsolutions.add-pdf.desktop` names the
hicolor icon.

Windows PDF files use resource 2 (`"add-pdf.exe",-2`) when ADD PDF is chosen as the default
reader; the app keeps resource 1. The document outline is adapted from Lucide `file-text`
1.49.0 (ISC); its badge and outlined lettering are original (`MIT OR Apache-2.0`), covered by
[LICENSE-document.txt](LICENSE-document.txt). Both icons are embedded, requiring no runtime
sidecar. This provides a file type icon; first-page thumbnails still need a thumbnail provider.

## Regenerate

```sh
packaging/icons.sh        # needs rsvg-convert (librsvg) and python3; iconutil on macOS for the .icns
cargo xtask assets        # then update the sha256 values in ATTRIBUTION.toml and run with --write
```
