"""Render the Full Throttle soundtrack, foley, launch cues and commentator."""
import subprocess
import numpy as np
from music import compose, envelope, glide, noise, rate, tau, time, write

# Two upshifts. Combustion pulses feed a noisy exhaust and a short intake chirp.
t = time(1.62)
rpm = 1580 + 6500*t
load = np.ones_like(t)
air = np.zeros_like(t)
for shift in (.61, 1.12):
    rpm -= 2870/(1+np.exp(-95*(t-shift)))
    load -= .86*np.exp(-((t-shift)/.055)**2)
    air += noise(t,550,1800)*np.exp(-((t-shift-.04)/.062)**2)
phase = tau*np.cumsum(rpm*(1+.009*np.sin(43*t)))/(rate*60)
motor = sum(a*np.sin(n*phase+.15*n) for n,a in [(1,.24),(2,.58),(4,.8),(6,.23),(8,.21)])
motor += (.32+.18*np.sin(phase*4))*noise(t,72,670)
write('fx10',(np.tanh(motor)*load+.15*air)*np.sin(np.pi*t/t[-1])**1.4,.61)

t = time(1.05)
blast = glide(t,182,49,43)*envelope(t,.002,6)
blast += .52*noise(t,58,270)*envelope(t,.006,5)
blast += .27*noise(t,360,3200)*envelope(t,.001,24)
blast += .19*noise(t,80,480)*envelope(t,.09,3.6)
for i,delay in enumerate([.09,.145,.24,.31]):
    u = np.maximum(0,t-delay)
    blast += (.18*noise(t,550,2400)+.13*np.sin(tau*(510+189*i)*u))*envelope(u,.001,39)
write('fx8',np.tanh(blast*1.6),.66)
for i,(start,end) in enumerate([(103,48),(235,590),(490,160),(660,990)]):
    t = time(.48)
    tone = glide(t,start,end,14)
    if i==0: tone += .53*noise(t,80,570)
    if i==1: tone *= np.sin(tau*8*t)
    if i==2: tone += .6*glide(t,611,230,15)
    if i==3: tone += np.sin(tau*1320*t)
    cue = tone*envelope(t,.004,13)
    write('fx'+str(i+23),cue+.55*np.roll(cue,round(rate*.109)),.57)

for i,words in enumerate(['Triple wreck!', 'Road royalty!', 'Family legend!', 'Knockout!']):
    subprocess.run(['ffmpeg','-loglevel','error','-y','-f','lavfi','-i',
        f'flite=text={words}:voice=kal16','-af',
        'asetrate=14300,aresample=44100,highpass=f=120,atempo=1.12,aecho=0.9:0.8:85:0.25,loudnorm=I=-18:TP=-3:LRA=8',
        '-ar','44100','-c:a','libvorbis',f'audio/voice3_{i}.ogg'],check=True)
compose(12,(35,138,'iviViiIV',[0,3,6,10,14],[12,10,7,14,15]))
