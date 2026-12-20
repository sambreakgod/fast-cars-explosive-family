#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/showroom
touch build/.gdignore
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
godot --resolution 640x360 --fixed-fps 24 --write-movie "$XDG_DATA_HOME/take.avi" --script tools/showroom_reel.gd
ffmpeg -loglevel error -y -i "$XDG_DATA_HOME/take.avi" -t 23 -vf 'scale=1280:720:flags=neighbor,fade=out:st=22.65:d=0.35' \
  -af 'afade=out:st=22:d=1' -c:v libx264 -crf 16 -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart build/showroom/Trailer.mp4
(cd build/showroom && zip -q -FS ../FastCars-1.7.0-Press.zip *.png Trailer.mp4)
