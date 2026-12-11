#!/bin/bash
# ocr-jp-lens.sh — Japanese screen OCR with Google Lens + translation
#
# Usage:
#   Bind it to a keyboard shortcut, press it, and drag over any Japanese text
#   on screen (Esc cancels). The recognized Japanese is copied to the clipboard
#   and a notification shows the original next to the Spanish translation.
#
# How it works:
#   1. slurp selects a screen region; spectacle captures the screen and
#      imagemagick crops it to that region.
#   2. The crop is sent to Google Lens through owocr's Lens engine
#      (far more accurate than Tesseract on screen text).
#   3. The text is translated with Gemini when an API key exists, otherwise
#      with translate-shell (Google Translate).
#
# Requirements:
#   pacman: slurp spectacle imagemagick wl-clipboard libnotify translate-shell python
#   owocr venv:
#     python -m venv ~/.local/share/ocr-jp/venv
#     ~/.local/share/ocr-jp/venv/bin/pip install --no-deps owocr
#     ~/.local/share/ocr-jp/venv/bin/pip install numpy pillow loguru curl_cffi "protobuf>=6.33.2" jaconv
#
# Optional:
#   Gemini API key in ~/.config/ocr-jp/gemini.key (chmod 600).
#   GEMINI_MODEL env var overrides the default model.
#
# Notes:
#   Lens uses an unofficial endpoint; if it breaks, update owocr:
#     ~/.local/share/ocr-jp/venv/bin/pip install -U --no-deps owocr

set -euo pipefail

VENV_PY="$HOME/.local/share/ocr-jp/venv/bin/python"
KEY_FILE="$HOME/.config/ocr-jp/gemini.key"
GEMINI_MODEL="${GEMINI_MODEL:-gemini-2.5-flash}"
TARGET_LANG="es"

TMP_FULL="$(mktemp /tmp/ocrjp_full_XXXXXX.png)"
TMP_IMG="$(mktemp /tmp/ocrjp_XXXXXX.png)"
trap 'rm -f "$TMP_FULL" "$TMP_IMG"' EXIT

fail() { notify-send -u critical -a "OCR-JP" "OCR-JP" "$1"; exit 1; }

[ -x "$VENV_PY" ] || fail "owocr venv not found at $VENV_PY"

AREA=$(slurp -b "#00000055" -c "#7aa2f7ff" -w 2 2>/dev/null) || exit 0

spectacle -b -n -f -o "$TMP_FULL" 2>/dev/null
GEOM=$(echo "$AREA" | sed -E 's/([0-9-]+),([0-9-]+) ([0-9]+)x([0-9]+)/\3x\4+\1+\2/')
magick "$TMP_FULL" -crop "$GEOM" +repage "$TMP_IMG" 2>/dev/null
[ -s "$TMP_IMG" ] || fail "Could not capture the image."

JP_TEXT=$("$VENV_PY" - "$TMP_IMG" << 'PY' 2>/dev/null
import sys
from pathlib import Path
from loguru import logger
logger.remove()
from owocr.ocr import GoogleLens

ok, res = GoogleLens()(Path(sys.argv[1]))
if not ok:
    print(f"__ERROR__{res}")
    sys.exit(0)

def line_text(line):
    if line.text:
        return line.text
    return "".join(w.text + (w.separator or "") for w in line.words).strip()

paras = []
for p in res.paragraphs:
    t = "".join(line_text(l) for l in p.lines).strip()
    if t:
        paras.append(t)
print("\n".join(paras))
PY
) || JP_TEXT="__ERROR__Python failed"

case "$JP_TEXT" in
    __ERROR__*) fail "Lens: ${JP_TEXT#__ERROR__}" ;;
    "")         fail "No text detected." ;;
esac

printf '%s' "$JP_TEXT" | wl-copy

TRANSLATED=""
ENGINE=""
if [ -s "$KEY_FILE" ]; then
    TRANSLATED=$(GEMINI_KEY="$(tr -d '[:space:]' < "$KEY_FILE")" GEMINI_MODEL="$GEMINI_MODEL" \
        "$VENV_PY" - "$JP_TEXT" "$TARGET_LANG" << 'PY' 2>/dev/null
import json, os, sys, urllib.request
text, lang = sys.argv[1], sys.argv[2]
prompt = (f"Translate the following Japanese text into the language with code '{lang}', naturally. "
          "Reply ONLY with the translation, no notes or quotes.\n\n" + text)
body = json.dumps({"contents": [{"parts": [{"text": prompt}]}]}).encode()
url = f"https://generativelanguage.googleapis.com/v1beta/models/{os.environ['GEMINI_MODEL']}:generateContent"
req = urllib.request.Request(url, data=body, headers={
    "Content-Type": "application/json", "x-goog-api-key": os.environ["GEMINI_KEY"]})
with urllib.request.urlopen(req, timeout=20) as r:
    data = json.load(r)
print(data["candidates"][0]["content"]["parts"][0]["text"].strip())
PY
    ) && ENGINE="Gemini" || TRANSLATED=""
fi
if [ -z "$TRANSLATED" ] && command -v trans >/dev/null; then
    TRANSLATED=$(trans -b -s ja -t "$TARGET_LANG" "$JP_TEXT" 2>/dev/null) && ENGINE="Google Translate" || TRANSLATED=""
fi

if [ -n "$TRANSLATED" ]; then
    notify-send -a "OCR-JP" -t 15000 "OCR-JP · $ENGINE" "$JP_TEXT

→ $TRANSLATED"
else
    notify-send -a "OCR-JP" "OCR-JP" "Copied (no translation): $JP_TEXT"
fi
