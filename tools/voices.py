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
        voice, speed = [('rms',1.00), ('slt',1.04), ('awb',.98)][speaker]
        for i, phrase in enumerate(phrases):
            script.write_text(phrase.replace('NOS-2000', 'Noss two thousand'))
            filters = ['highpass=f=105','lowpass=f=6200',f'atempo={speed}',
                       'acompressor=threshold=0.09:ratio=2.5:attack=10:release=110']
            if speaker == 2:
                filters += ['tremolo=f=28:d=.19','aecho=0.85:0.8:65:0.11']
            filters += ["equalizer=f=3600:t=q:w=1.5:g=-2.5","deesser=i=0.35:m=0.45",'loudnorm=I=-18:TP=-3:LRA=8']
            subprocess.run(['ffmpeg','-loglevel','error','-y','-f','lavfi','-i',
                            f'flite=textfile={script}:voice={voice}', '-af',','.join(filters),
                            '-ar','44100','-c:a','libvorbis','-q:a','4',
                            f'audio/voice{speaker}_{i}.ogg'],check=True)
