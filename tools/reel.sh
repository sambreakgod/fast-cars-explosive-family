#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/reel build/press
export XDG_DATA_HOME="$(mktemp -d "$PWD/build/family-test.XXXXXX")"
godot --audio-driver Dummy --resolution 640x360 --fixed-fps 24 --script tools/reel.gd
ffmpeg -loglevel error -y -framerate 24 -i build/reel/%04d.png -stream_loop -1 -i audio/track7.ogg \
  -t 24 -vf 'scale=1280:720:flags=neighbor,fade=in:d=0.35,fade=out:st=23.5:d=0.5' \
  -af 'afade=in:d=0.3,afade=out:st=22.5:d=1.5' -c:v libx264 -crf 16 -pix_fmt yuv420p \
  -c:a aac -b:a 192k -movflags +faststart build/press/Trailer.mp4
for frame in 0020 0064 0103 0228 0298 0352 0406 0440 0487; do
    ffmpeg -loglevel error -y -i build/reel/$frame.png -vf 'scale=1920:1080:flags=neighbor' build/press/$frame.png
done
mv build/press/0020.png build/press/Cover.png
(cd build/press && zip -q -FS ../FastCars-Press.zip *.png Trailer.mp4)
