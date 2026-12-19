#!/usr/bin/env bash
# ============================================================
#  Arduino IDE 2.x - Mirror & Board URLs Setup (Linux / macOS)
# ============================================================
set -euo pipefail

# --- Mirror URLs (boards + libraries) ---
MIRROR_BOARD_URL="https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-mirror/main/package_index.json"
MIRROR_LIB_URL="https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-libraries-mirror/main/library_index.json"

# --- Third-party board URLs (popular) ---
THIRD_PARTY_URLS=(
  "https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json"
  "https://raw.githubusercontent.com/esp8266/esp8266.github.io/master/stable/package_esp8266com_index.json"
  "https://raw.githubusercontent.com/stm32duino/BoardManagerFiles/main/package_stmicroelectronics_index.json"
  "https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json"
)

# --- 1) Arduino IDE must be closed ---
if pgrep -f "Arduino IDE" >/dev/null 2>&1 || pgrep -f "arduino-ide" >/dev/null 2>&1; then
  echo "Please close Arduino IDE first, then run again."
  read -r -p "Press Enter to exit..." _
  exit 1
fi

# --- 2) Locate arduino-cli.yaml ---
CANDIDATES=(
  "$HOME/.arduino15/arduino-cli.yaml"
  "$HOME/Library/Arduino15/arduino-cli.yaml"
  "$HOME/.arduinoIDE/arduino-cli.yaml"
)
CONFIG=""
for f in "${CANDIDATES[@]}"; do
  if [ -f "$f" ]; then CONFIG="$f"; break; fi
done
if [ -z "$CONFIG" ]; then
  # fall back to first candidate
  CONFIG="${CANDIDATES[0]}"
fi
mkdir -p "$(dirname "$CONFIG")"

# --- 3) Backup existing config (if any) ---
if [ -f "$CONFIG" ]; then
  cp "$CONFIG" "${CONFIG}.bak-$(date +%Y%m%d-%H%M%S)"
fi

# --- 4) Perform merge with a small Python helper ---
# We use Python because it handles YAML-like parsing more reliably than
# sed/awk for nested blocks.
python3 - "$CONFIG" "$MIRROR_BOARD_URL" "$MIRROR_LIB_URL" "${THIRD_PARTY_URLS[@]}" <<'PY'
import os, sys, re, datetime

config_path = sys.argv[1]
mirror_board = sys.argv[2]
mirror_lib   = sys.argv[3]
third_party  = sys.argv[4:]

lines = []
if os.path.exists(config_path):
    with open(config_path, "r", encoding="utf-8") as f:
        lines = f.read().splitlines()

# --- Parse board_manager.additional_urls ---
existing = []
out = []
in_bm = False
skip_list = False
done = False

for l in lines:
    if skip_list:
        m = re.match(r'^\s+-\s*(.+?)\s*$', l)
        if m:
            existing.append(m.group(1).strip("'\""))
            continue
        else:
            skip_list = False
    if re.match(r'^board_manager:\s*$', l):
        in_bm = True
        out.append(l)
        continue
    if in_bm and re.match(r'^\S', l):
        in_bm = False
    if in_bm and re.match(r'^\s+additional_urls:\s*(.*)$', l):
        inline = re.match(r'^\s+additional_urls:\s*(.*)$', l).group(1).strip()
        if re.match(r'^\[(.*)\]$', inline):
            for u in inline[1:-1].split(','):
                u = u.strip().strip("'\"")
                if u: existing.append(u)
        else:
            skip_list = True
        out.append("  __URLS__")
        done = True
        continue
    out.append(l)

# Merge + dedupe
all_urls = []
seen = set()
for u in existing + [mirror_board] + third_party:
    if u and u not in seen:
        seen.add(u)
        all_urls.append(u)

board_block = "  additional_urls:\n" + "\n".join(f"    - {u}" for u in all_urls)

if done:
    text = "\n".join(out).replace("  __URLS__", board_block)
elif any(re.match(r'^board_manager:\s*$', l) for l in lines):
    text = re.sub(r'(?m)^board_manager:\s*$', "board_manager:\n" + board_block, "\n".join(out))
else:
    text = "\n".join(out).rstrip() + "\nboard_manager:\n" + board_block + "\n"

# --- Remove any existing library: block, then append fresh one ---
clean = []
in_lib = False
for l in text.splitlines():
    if re.match(r'^library:\s*$', l):
        in_lib = True
        continue
    if in_lib and re.match(r'^\S', l):
        in_lib = False
    if not in_lib:
        clean.append(l)
text = "\n".join(clean).rstrip()
text += f"\nlibrary:\n  index_url: {mirror_lib}\n"

# --- Write back ---
with open(config_path, "w", encoding="utf-8", newline="\n") as f:
    f.write(text.rstrip() + "\n")

print("\nDone. Configuration updated at:")
print("  " + config_path)
print("\nBoard Manager URLs:")
for u in all_urls:
    print("  " + u)
print("\nLibrary index URL:")
print("  " + mirror_lib)
print("\nOpen Arduino IDE > Tools > Board > Boards Manager and install your board.")
print("Then open Sketch > Include Library > Manage Libraries for libraries.")
PY
