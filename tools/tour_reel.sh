#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/tour
touch build/.gdignore
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
godot --audio-driver Dummy --resolution 640x360 --fixed-fps 24 --script tools/tour_reel.gd
ffmpeg -loglevel error -y -framerate 24 -i build/tour/%04d.png -i audio/track11.ogg -t 12 \
    -vf 'scale=1280:720:flags=neighbor,fade=out:st=11.65:d=0.35' -af 'afade=out:st=10.8:d=1.2' \
    -c:v libx264 -crf 16 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart build/WorldTour.mp4
