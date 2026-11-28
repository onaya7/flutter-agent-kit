#!/usr/bin/env bash
# Renders one app's config into store-ready PNGs: ./render.sh <app>.json [variant...]   (default: every variant)
# Output: output/<name>/<variant>/<size name>/NN.png and output/<name>/<variant>/overview.png,
# where <name> is the config's "name", or "<app>-screenshots" from the file name.
set -euo pipefail
cd "$(dirname "$0")"
CONFIG="${1:?usage: render.sh <app>.json [variant...]}"
shift
[[ -f $CONFIG ]] || { echo "No such config: $CONFIG" >&2; exit 1; }

CHROME="${CHROME:-}"
for c in "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" google-chrome google-chrome-stable chromium chromium-browser; do
  [[ -n $CHROME ]] && break
  if [[ -x $c ]] || command -v "$c" >/dev/null 2>&1; then CHROME="$c"; fi
done
[[ -n $CHROME ]] || { echo "No Chrome or Chromium found; set CHROME=/path/to/chrome" >&2; exit 1; }

# Prints "name <folder>", then "<variant> <frame count>" per variant, then "size <name> <platform> <w> <h>" per size.
plan="$(python3 -I - "$CONFIG" "$@" <<'PY'
import json, os, sys
path, wanted = sys.argv[1], sys.argv[2:]
cfg = json.load(open(path))
print("name", cfg.get("name") or os.path.splitext(os.path.basename(path))[0] + "-screenshots")
for v in wanted or list(cfg["variants"]):
    print(v, len(cfg["variants"][v]["frames"]))
sizes = cfg.get("sizes") or [
    {"name": "ios-6.9", "platform": "ios", "w": 1290, "h": 2796},
    {"name": "android-phone", "platform": "android", "w": 1080, "h": 1920},
]
for s in sizes:
    print("size", s["name"], s["platform"], s["w"], s["h"])
PY
)"

shoot() { # url width height out
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --allow-file-access-from-files \
    --force-device-scale-factor=1 --window-size="$2,$3" --virtual-time-budget=6000 \
    --screenshot="$4" "$1" >/dev/null 2>&1
}

name="$(sed -n 's/^name //p' <<<"$plan")"
sizes="$(grep '^size ' <<<"$plan")"
root="output/$name"
while read -r v count; do
  [[ $v == size || $v == name ]] && continue
  while read -r _ size platform w h; do
    out="$root/$v/$size"
    mkdir -p "$out"
    for i in $(seq 1 "$count"); do
      shoot "file://$PWD/frame.html?c=$CONFIG&v=$v&f=$i&p=$platform&w=$w&h=$h" "$w" "$h" "$PWD/$out/$(printf '%02d' "$i").png"
    done
    echo "$out ($count)"
  done <<<"$sizes"
  shoot "file://$PWD/preview.html?c=$CONFIG&o=$root&v=$v" $((count * 300 + 120)) 1240 "$PWD/$root/$v/overview.png"
done <<<"$plan"
