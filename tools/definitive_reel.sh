#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/definitive
touch build/.gdignore
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
godot --resolution 640x360 --fixed-fps 24 --write-movie "$XDG_DATA_HOME/take.avi" --script tools/definitive_reel.gd
ffmpeg -loglevel error -y -i "$XDG_DATA_HOME/take.avi" -t 24 -vf 'scale=1280:720:flags=neighbor,fade=out:st=23.65:d=0.35' \
  -af 'afade=out:st=23:d=1' -c:v libx264 -crf 16 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart build/definitive/Trailer.mp4
(cd build/definitive && zip -q -FS ../FastCars-1.6.0-Press.zip *.png Trailer.mp4)
