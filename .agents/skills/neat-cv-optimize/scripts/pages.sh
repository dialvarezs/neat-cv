#!/usr/bin/env bash
# Compiles a .typ file and outputs the PDF page count.
# Usage: pages.sh <path/to/file.typ>
set -euo pipefail

[ $# -eq 1 ] || { echo "Usage: $0 <file.typ>" >&2; exit 1; }

SRC="$1"
[ -f "$SRC" ] || { echo "File not found: $SRC" >&2; exit 1; }

# Always work from the repository root
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT"

OUT=".cv-pages-check.pdf"
trap 'rm -f "$OUT"' EXIT

typst compile "$SRC" "$OUT" >/dev/null 2>&1

PAGES="$(pdfinfo "$OUT" | awk '/^Pages:/ {print $2}')"
echo "$SRC: $PAGES page(s)"

if [ "${PAGES:-0}" -gt 2 ]; then
  echo "WARNING: more than 2 pages — apply cv-optimize cutting stages." >&2
  exit 2
fi
