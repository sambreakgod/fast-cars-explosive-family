"""Bake the game's original dialogue. Requires espeakng-loader 0.2.4, NumPy and ffmpeg."""
import ctypes as ct
import json
from pathlib import Path
import subprocess

import espeakng_loader as loader
import numpy as np

source = Path("scripts/freeway.gd").read_text()
lines = json.loads(source.split("const LINES = ")[1].split("const CIV")[0])
lib = loader.load_library()
data = str(Path(loader.get_data_path()).parent).encode()
rate = lib.espeak_Initialize(2, 80, data, 0)  # synchronous synthesis
assert rate > 0
samples = bytearray()

@ct.CFUNCTYPE(ct.c_int, ct.c_void_p, ct.c_int, ct.c_void_p)
def receive(ptr, count, events):
    if ptr:
        samples.extend(ct.string_at(ptr, count * 2))
    return 0

lib.espeak_SetSynthCallback(receive)
for speaker, phrases in enumerate(lines):
    voice, speed, pitch = [(b'en-us+m3', 173, 28), (b'en-us+f3', 188, 58),
                           (b'en+m2', 161, 30)][speaker]
    assert lib.espeak_SetVoiceByName(voice) == 0
    for param, val in [(1, speed), (3, pitch), (4, 8 if speaker==2 else 53)]:
        assert lib.espeak_SetParameter(param, val, 0) == 0
    for i, phrase in enumerate(phrases):
        samples.clear()
        raw = phrase.encode()
        assert lib.espeak_Synth(raw, len(raw)+1, 0, 1, 0, 1, None, None) == 0
        x = np.frombuffer(bytes(samples), dtype='<i2').astype(float)
        assert len(x) > rate * .4 and np.max(abs(x)) > 1000
        x /= np.max(abs(x))
        if speaker == 2:
            x *= .64 + .36 * np.cos(2*np.pi*41*np.arange(len(x))/rate)
        x = np.tanh(x * 2.8)
        x[int(.086*rate):] += .18*x[:-int(.086*rate)]
        subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(rate),
                        '-ac','1','-i','-','-af','highpass=f=100,lowpass=f=7500',
                        '-c:a','libvorbis','-q:a','4',f'audio/voice{speaker}_{i}.ogg'],
                       input=(x*.78).astype('f').tobytes(),check=True)
