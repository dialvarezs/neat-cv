#!/usr/bin/env bash
# Starts "typst watch" for the CV template in the background and opens the
# generated PDF with the system's default PDF viewer. Usage: watch.sh [start|stop]
set -euo pipefail

# Always work from the repository root
ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$ROOT"

SRC="template/letter.typ"
WATCH_SRC="template/letter.watch.typ"
PDF="template/letter.pdf"
LOG="/tmp/typst-watch-neat-cv-letter.log"
PGREP_PATTERN="typst watch .* $WATCH_SRC"

# Rewrite the template's registry import to the local library (like the
# justfile's local builds), so edits to src/ are picked up by the watch
make_watch_source() {
  sed 's|#import "@preview/neat-cv:[0-9.]*"|#import "../lib.typ"|' "$SRC" > "$WATCH_SRC"
}

stop_watch() {
  if pgrep -f "$PGREP_PATTERN" >/dev/null 2>&1; then
    pkill -f "$PGREP_PATTERN" && echo "Watch process stopped."
  else
    echo "No running watch process found."
  fi
  rm -f "$WATCH_SRC"
}

start_watch() {
  make_watch_source

  if pgrep -f "$PGREP_PATTERN" >/dev/null 2>&1; then
    echo "Watch process already running."
  else
    nohup typst watch --root . "$WATCH_SRC" "$PDF" >"$LOG" 2>&1 &
    echo "typst watch started (PID $!, log: $LOG)."
  fi

  # Briefly wait for the first PDF generation
  for _ in $(seq 1 30); do
    [ -f "$PDF" ] && break
    sleep 0.5
  done

  if [ -f "$PDF" ]; then
    xdg-open "$PDF" >/dev/null 2>&1 &
    echo "PDF opened: $ROOT/$PDF"
  else
    echo "Warning: $PDF was not created. See log: $LOG" >&2
    exit 1
  fi
}

case "${1:-start}" in
  stop) stop_watch ;;
  start) start_watch ;;
  *) echo "Usage: $0 [start|stop]" >&2; exit 1 ;;
esac
