"""Render original lines locally with FFmpeg's CMU Flite filter."""
import json
from pathlib import Path
import subprocess
import tempfile

source = Path("scripts/freeway.gd").read_text()
lines = json.loads(source.split("const LINES = ")[1].split("const CIV")[0])
with tempfile.TemporaryDirectory() as folder:
    script = Path(folder) / "line.txt"
    for speaker, phrases in enumerate(lines):
        voice, speed = [('rms',1.04), ('slt',1.10), ('awb',.98)][speaker]
        for i, phrase in enumerate(phrases):
            script.write_text(phrase.replace('NOS-2000', 'Noss two thousand'))
            filters = ['highpass=f=95','lowpass=f=6800',f'atempo={speed}',
                       'acompressor=threshold=0.09:ratio=2.5:attack=10:release=110']
            if speaker == 2:
                filters += ['tremolo=f=38:d=.42','aecho=0.85:0.8:55:0.22']
            filters += ['loudnorm=I=-18:TP=-3:LRA=8']
            subprocess.run(['ffmpeg','-loglevel','error','-y','-f','lavfi','-i',
                            f'flite=textfile={script}:voice={voice}', '-af',','.join(filters),
                            '-ar','44100','-c:a','libvorbis','-q:a','4',
                            f'audio/voice{speaker}_{i}.ogg'],check=True)
