#!/usr/bin/env bash
# Record an in-engine guided playthrough with the actual game and its own mix.
set -euo pipefail
cd "$(dirname "$0")/.."
: "${GODOT:=godot}"
mkdir -p build/tour
out="$PWD/build/tour"
"$GODOT" --headless --path game --import >"$out/import.log" 2>&1
"$GODOT" --path game --disable-vsync --resolution 1440x810 --fixed-fps 24 \
  --write-movie "$out/tour.avi" --quit-after 1580 -- --film
ffmpeg -nostdin -y -loglevel error -i "$out/tour.avi" -i docs/导览字幕.srt \
  -map 0:v:0 -map 0:a:0 -map 1:0 \
  -vf 'scale=1440:810:in_range=full:out_range=limited:out_color_matrix=bt709,format=yuv420p' \
  -c:v libx264 -preset medium -crf 17 -colorspace bt709 -color_primaries bt709 -color_trc bt709 \
  -c:a aac -b:a 192k -ar 48000 -af 'volume=14dB,alimiter=limit=0.74:attack=6:release=100:level=0:latency=1,afade=t=out:st=58.5:d=2.4' \
  -c:s mov_text -metadata:s:s:0 language=zho -metadata:s:s:0 handler_name=简体中文 -disposition:s:0 0 \
  -metadata title='晴岚小站 · 海风集市实机导览' -movflags +faststart "$out/Qinglan-Tour.mp4"
python3 tools/optional_captions.py "$out/Qinglan-Tour.mp4"
