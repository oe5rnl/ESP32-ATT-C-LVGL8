#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

usage() {
  echo "Verwendung: $0 [MARKDOWN_DATEI_ODER_VERZEICHNIS ...]"
  echo "Ohne Argumente werden alle .md-Dateien im Projektverzeichnis umgewandelt."
}

if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
  usage
  exit 0
fi

if ! command -v python3 >/dev/null 2>&1 || ! python3 -c 'import markdown' 2>/dev/null; then
  echo "FEHLER: Python 3 mit dem Modul 'markdown' wird benötigt (Debian/Ubuntu: sudo apt install python3-markdown)." >&2
  exit 1
fi

browser=""
for tool in google-chrome google-chrome-stable chromium chromium-browser; do
  if command -v "$tool" >/dev/null 2>&1; then
    browser="$(command -v "$tool")"
    break
  fi
done
if [[ -z "$browser" ]]; then
  echo "FEHLER: Google Chrome oder Chromium wird benötigt." >&2
  exit 1
fi

markdown_files=()

if (($# == 0)); then
  while IFS= read -r -d '' file; do
    markdown_files+=("$file")
  done < <(
    find "$SCRIPT_DIR" \
      -type d \( -name .git -o -name .pio -o -name venv \) -prune -o \
      -type f -name '*.md' -print0
  )
else
  for path in "$@"; do
    if [[ -f "$path" && "$path" == *.md ]]; then
      markdown_files+=("$path")
    elif [[ -d "$path" ]]; then
      while IFS= read -r -d '' file; do
        markdown_files+=("$file")
      done < <(
        find "$path" \
          -type d \( -name .git -o -name .pio -o -name venv \) -prune -o \
          -type f -name '*.md' -print0
      )
    else
      echo "FEHLER: '$path' ist keine Markdown-Datei oder kein Verzeichnis." >&2
      exit 1
    fi
  done
fi

if ((${#markdown_files[@]} == 0)); then
  echo "Keine Markdown-Dateien gefunden."
  exit 0
fi

temp_dir="$(mktemp -d)"
trap 'rm -rf "$temp_dir"' EXIT

for file in "${markdown_files[@]}"; do
  source_dir="$(cd "$(dirname "$file")" && pwd)"
  filename="$(basename "$file")"
  pdf="${filename%.md}.pdf"
  echo "Erzeuge: $source_dir/$pdf"
  python3 - "$source_dir/$filename" "$temp_dir/document.html" <<'PY'
import html
from pathlib import Path
import sys

import markdown

source = Path(sys.argv[1])
body = markdown.markdown(
    source.read_text(encoding="utf-8"),
    extensions=["fenced_code", "tables", "sane_lists"],
)
base = html.escape(source.parent.as_uri() + "/", quote=True)
title = html.escape(source.stem)
Path(sys.argv[2]).write_text(f"""<!doctype html>
<html><head><meta charset="utf-8"><base href="{base}"><title>{title}</title>
<style>
@page {{ size: A4; margin: 15mm; }}
body {{ font: 10pt sans-serif; line-height: 1.4; }}
pre {{ font-size: 7pt; white-space: pre-wrap; overflow-wrap: anywhere; }}
code {{ font-family: monospace; }}
table {{ border-collapse: collapse; }}
th, td {{ border: 1px solid #999; padding: 3px 6px; }}
img {{ max-width: 100%; height: auto; }}
</style></head><body>{body}</body></html>""", encoding="utf-8")
PY
  html_url="$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).as_uri())' "$temp_dir/document.html")"
  rm -f "$temp_dir/document.pdf"
  if ! "$browser" --headless --disable-gpu --no-pdf-header-footer \
    --allow-file-access-from-files --user-data-dir="$temp_dir/chrome-profile" \
    --print-to-pdf="$temp_dir/document.pdf" "$html_url" >"$temp_dir/chrome.log" 2>&1; then
    echo "FEHLER: PDF-Erstellung für '$file' fehlgeschlagen:" >&2
    cat "$temp_dir/chrome.log" >&2
    exit 1
  fi
  if [[ ! -s "$temp_dir/document.pdf" ]]; then
    echo "FEHLER: Browser hat kein PDF für '$file' erstellt." >&2
    cat "$temp_dir/chrome.log" >&2
    exit 1
  fi
  mv -f "$temp_dir/document.pdf" "$source_dir/$pdf"
done
