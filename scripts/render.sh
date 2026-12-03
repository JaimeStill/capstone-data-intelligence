#!/usr/bin/env bash
# render draws every diagram of the deck: each presentation/assets/*.typ compiles with Typst to an
# SVG beside it, and resvg rasterizes that SVG to a PNG beside it, 3840 pixels wide on the deck's
# dark background, because presenterm shows raster images only. A diagram that fails to compile or
# rasterize fails the run.
# Run it through `mise run render`.
set -euo pipefail
cd "$(dirname "$0")/../presentation"

width=3840
background="#1f1f28"

shopt -s nullglob
count=0
for typ in assets/*.typ; do
  base=${typ%.typ}
  echo "render: $typ"
  typst compile --root . "$typ" "$base.svg"
  resvg --width "$width" --background "$background" "$base.svg" "$base.png"
  count=$((count + 1))
done
echo "render: $count diagram(s)"
