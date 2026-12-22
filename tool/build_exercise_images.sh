#!/usr/bin/env bash
# Converts the original exercise images in design/exercise_images/ into the
# app-ready assets/exercises/<slug>.webp files (600 px, WebP).
#
# Usage: tool/build_exercise_images.sh
# File names in design/ must equal the exercise slug (e.g. bench_press.jpg).
# Simple variants ("Bench Press.jpeg", "bench-press.PNG") are normalised first.
set -euo pipefail

cd "$(dirname "$0")/.."
SRC=design/exercise_images
OUT=assets/exercises
SIZE=600
QUALITY=80

command -v cwebp >/dev/null || { echo "cwebp not found (brew install webp)"; exit 1; }
mkdir -p "$OUT"

# 1) Normalise source names: lowercase, spaces/hyphens -> _, .jpeg -> .jpg
for f in "$SRC"/*; do
  [ -f "$f" ] || continue
  base=$(basename "$f")
  name="${base%.*}"
  ext=$(printf '%s' "${base##*.}" | tr '[:upper:]' '[:lower:]')
  [ "$ext" = "jpeg" ] && ext=jpg
  slug=$(printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | tr ' -' '__' | tr -s '_')
  target="$SRC/$slug.$ext"
  if [ "$f" != "$target" ]; then
    [ -e "$target" ] && { echo "skip: $base ($target exists)"; continue; }
    mv "$f" "$target"
    echo "renamed: $base -> $slug.$ext"
  fi
done

# 2) Convert to WebP (only when missing or the source is newer)
for f in "$SRC"/*.jpg "$SRC"/*.png; do
  [ -f "$f" ] || continue
  slug=$(basename "${f%.*}")
  out="$OUT/$slug.webp"
  if [ ! -f "$out" ] || [ "$f" -nt "$out" ]; then
    cwebp -quiet -q "$QUALITY" -resize "$SIZE" 0 "$f" -o "$out"
    echo "built: $out ($(du -k "$out" | cut -f1) KB)"
  fi
done
