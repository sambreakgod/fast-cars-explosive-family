"""Original stereo breakbeats and arcade foley. Requires NumPy, SciPy and FFmpeg."""
import subprocess
import numpy as np
from scipy.signal import butter, sosfilt

rng = np.random.default_rng(2000)
rate = 44100
tau = 2*np.pi


def write(name, samples, peak):
    samples *= peak / np.max(np.abs(samples))
    subprocess.run(['ffmpeg', '-loglevel', 'error', '-y', '-f', 'f32le',
                    '-ar', str(rate), '-ac', str(1 if samples.ndim == 1 else 2),
                    '-i', '-', '-c:a', 'libvorbis', '-q:a', '4', 'audio/'+name+'.ogg'],
                   input=samples.astype('<f4').tobytes(), check=True)


def time(length):
    return np.arange(round(rate*length))/rate


def envelope(t, attack, decay):
    return (1-np.exp(-t/attack))*np.exp(-decay*t)*np.clip((t[-1]-t)/.025, 0, 1)


def noise(t, low, high):
    band = butter(2, [low, high], btype='bandpass', fs=rate, output='sos')
    x = sosfilt(band, rng.normal(size=len(t)))
    return x/np.std(x)


def glide(t, start, end, speed):
    return np.sin(tau*(end*t + (start-end)*(1-np.exp(-speed*t))/speed))


def hz(note):
    return 440*2**((note-69)/12)


# Tonic, tempo, eight-bar progression, syncopated kick pattern and lead contour.
sessions = [
    (38, 94,  'iVIvViIV', [0, 6, 10],       [7, 10, 12, 3, 2]),
    (33, 108, 'iVIviIVv', [0, 3, 7, 10],    [12, 7, 3, 5, 10]),
    (35, 114, 'iIvViIvV', [0, 6, 9, 14],    [3, 2, 7, 12, 10]),
    (40, 126, 'iVvIiVvV', [0, 4, 8, 12],    [7, 12, 14, 15, 10]),
    (36, 102, 'ivIViVIv', [0, 5, 7, 10],    [10, 7, 5, 3, 7]),
    (37, 128, 'iIviIVvi', [0, 3, 8, 11],    [12, 14, 7, 3, 2]),
    (34, 144, 'iiIViiVv', [0, 3, 6, 8, 14], [0, 7, 12, 10, 3]),
    (38, 136, 'IiVvIiVv', [0, 4, 8, 12],    [12, 15, 19, 17, 14]),
    (31, 134, 'iiviViIv', [0, 3, 6, 10, 11], [12, 7, 15, 14, 10]),
    (41, 116, 'iIVvIiVv', [0, 3, 7, 11], [12, 7, 10, 14, 15]),
    (33, 122, 'iviViviI', [0, 5, 8, 10], [0, 1, 7, 12, 8]),
    (32, 142, 'iiVviiVI', [0, 2, 6, 8, 14], [7, 6, 12, 10, 3]),
]
# Bass intervals and close keyboard voicings in natural minor.
harmony = {'i': (0, [3, 7, 10, 14]), 'I': (-4, [3, 7, 8, 12]),
           'V': (-2, [2, 5, 10, 12]), 'v': (5, [3, 5, 8, 12])}


def compose(index, session):
    tonic, bpm, progression, kicks, motif = session
    step = 15/bpm
    song = np.zeros((round(256*step*rate), 2))

    def add(pos, x, pan=0):
        start = round(pos*step*rate) % len(song)
        stereo = x[:, None]*np.sqrt([1-pan, 1+pan])
        count = min(len(x), len(song)-start)
        song[start:start+count] += stereo[:count]
        song[:len(x)-count] += stereo[count:]

    for bar in range(16):
        offset = bar*16
        root, chord = harmony[progression[bar % 8]]
        breakdown = bar in (8, 9)
        for beat in ([0] if breakdown else kicks):
            t = time(.35)
            add(offset+beat, .72*glide(t, 161, 49, 44)*envelope(t, .001, 13))
        for beat in ([8] if breakdown else [4, 12]):
            t = time(.28)
            snare = (.26*glide(t, 223, 168, 55)+.13*noise(t, 700, 6100))*envelope(t, .001, 19)
            add(offset+beat+.027, snare)
            add(offset+beat+.11, snare*.32, .35)
        for beat in range(0, 16, 4 if breakdown else 2):
            t = time(.21)
            hat = noise(t, 4900, 10600)*envelope(t, .001, 19 if beat == 14 else 62)
            add(offset+beat+(.07 if beat % 4 else 0), hat*rng.uniform(.027, .049), .32)
        if bar % 4 == 3:
            for beat in [13, 14.5, 15.5]:
                t = time(.17)
                add(offset+beat, .2*glide(t, 170, 93, 16)*envelope(t, .002, 22), -.38)
        for beat, duration, shift in [(0, 5, 0), (6, 1.6, 12), (8, 4, 0), (13, 2, 7)]:
            if breakdown and beat: continue
            t = time(step*duration)
            phase = tau*hz(tonic+root+shift)*t
            bass = np.sin(phase)+.32*np.sin(2*phase)+.11*np.sin(3*phase)
            add(offset+beat, .33*bass*envelope(t, .016, 2.7))
        for j, note in enumerate(chord):
            t = time(step*18)
            phase = tau*hz(tonic+24+note)*t
            keys = np.sin(phase+.48*np.sin(phase*2)*np.exp(-t*5))
            pan = [-.6, .32, -.24, .58][j]
            add(offset+j*.04, .096*keys*envelope(t, .009, 1.45), pan)
            pad = np.sin(phase*1.003)+.45*np.sin(phase*.997)
            add(offset, .046*pad*envelope(t, .25, .68), -pan)
        if index in (1, 4, 6, 7, 12) and not breakdown:
            # Muted fifths, lightly driven, then rolled off like a speaker cabinet.
            for beat in [2, 6, 10, 11.5] if bar % 2 else [2, 7, 10]:
                t = time(.31)
                phase = tau*hz(tonic+root+12)*t
                chord_hit = np.tanh(1.4*(np.sin(phase)+.72*np.sin(phase*1.5)+.2*np.sin(phase*3)))
                amp = sosfilt(butter(2, 2300, fs=rate, output='sos'), chord_hit)
                add(offset+beat, .16*amp*envelope(t, .004, 14), -.42)
        if bar % 2 == 0 and bar != 8:
            for j, beat in enumerate([2, 5, 10, 15, 22] if bar < 8 else [0, 3, 7, 14, 19]):
                t = time(.98)
                phase = tau*hz(tonic+24+motif[j])*t
                lead = (.12*np.sin(phase)+.04*np.sin(phase*2.002))*envelope(t, .013, 4.6)
                add(offset+beat, lead, -.18)
                add(offset+beat+3, lead*.29, .54)
                add(offset+beat+6, lead*.12, -.6)
        # Each district gets a contrasting instrumental break and response.
        if index in range(1,6) and bar%4 in (1,3):
            rhythms = [[1,4,7,11],[3,6,9,14],[0,2,5,8,10,13],[0,5,7,12],[2,3,8,11,14]]
            for j,beat in enumerate(rhythms[index-1]):
                t = time(.6)
                phase = tau*hz(tonic+12+motif[j%5])*t
                if index==1:  # Muted west-coast guitar double stops
                    riff = np.tanh(np.sin(phase)+.55*np.sin(phase*1.5))*envelope(t,.008,10)
                elif index==2:  # Syncopated low garage bass
                    riff = np.sin(phase*.5+.65*np.sin(phase))*envelope(t,.03,6)
                elif index==3:  # Bright FM chimes
                    riff = np.sin(phase*2+.52*np.sin(phase*4.01)*np.exp(-t*12))*envelope(t,.004,8)
                elif index==4:  # Slide into a desert tremolo lead
                    riff = np.sin(phase-.95*np.exp(-t*13))*(.7+.3*np.sin(t*tau*7))*envelope(t,.014,4)
                else:  # Gated digital arpeggio
                    riff = np.sin(phase+.8*np.sin(phase*3))*envelope(t,.003,15)
                add(offset+beat,.115*riff,(-1)**j*.38)
                add(offset+beat+2,.037*riff,(-1)**(j+1)*.43)
        if index in (9,10,13) and bar%4!=0:
            for j, beat in enumerate([1,4,6,9,12] if index in (9,13) else [0,3,5,8,11]):
                t = time(.6)
                phase = tau*hz(tonic+root+12+motif[j])*t
                lead = np.sin(phase+.6*np.sin(phase*2)) if index in (9,13) else np.sin(phase-.8*np.exp(-t*16))+.3*np.sin(2*phase)
                hit = .14*lead*envelope(t,.003,8)
                add(offset+beat,hit,.33)
                add(offset+beat+2,.3*hit,-.36)
        if index in (8,11,12,14) and not breakdown:
            # Double-tracked muted fifths with a longer turnaround.
            for beat in [0,3,6,7,10,13]:
                for side in [-1,1]:
                    t = time(.41)
                    phase = tau*hz(tonic+root+12+(.05*side))*t
                    chord = np.sin(phase)+.66*np.sin(1.5*phase)+.27*np.sin(phase*2)
                    amp = sosfilt(butter(2,1800,fs=rate,output="sos"), np.tanh(2.7*chord))
                    add(offset+beat+.03*side,.125*amp*envelope(t,.004,7 if beat==13 else 17),side*.72)
        # Answer the lead with a picked octave riff in the second half.
        if bar >= 9 and bar % 2:
            for j, beat in enumerate([1, 6, 8, 11, 14]):
                t = time(.65)
                phase = tau*hz(tonic+12+motif[4-j])*t
                pluck = (.105*np.sin(phase)+.052*np.sin(2*phase)+.024*np.sin(3*phase))
                pluck *= envelope(t,.004,6.2)
                add(offset+beat,pluck,.28)
                add(offset+beat+3,pluck*.23,-.55)
    # Short stereo room reflections wrap across the seam.
    for delay, amount in [(.029,.064),(.047,.041),(.081,.026)]:
        song += np.roll(song[:,::-1],round(rate*delay),axis=0)*amount
    write('track'+str(index), song, .71)


def effect(i):
    t = time([.19, .28, .34, .22, .21, .39, .27, .46, .68, .29, .68, .38, .36, .11, .39, .33, .94][i])
    env = envelope(t, .005, 7)
    if i < 8:
        low = [145, 205, 94, 170, 240, 310, 220, 72][i]
        whoosh = noise(t, 320, 1900)*t*np.exp(-t*20)*9
        x = .55*glide(t, low, low*2.4, 14)*env+whoosh
        if i in (1, 6):
            x += np.roll(x, int(rate*.076))*.62
        if i == 5:
            x += .32*np.sin(tau*low*1.5*t)*env*(1+np.sin(tau*13*t))
    elif i == 8:
        x = (glide(t, 141, 43, 28)+.43*noise(t, 60, 410))*envelope(t, .002, 7.6)
        x += .29*noise(t, 670, 4200)*envelope(t, .001, 21)
        x += .18*noise(t, 110, 680)*envelope(t, .07, 5)
    elif i == 9:
        x = np.zeros_like(t)
        for j, f in enumerate([440, 660, 880]):
            u = np.maximum(0, t-.057*j)
            x += np.sin(tau*f*u)*envelope(u, .006, 19)
    elif i == 10:
        phase = tau*np.cumsum(42+109*t-39/(1+np.exp(-85*(t-.38))))/rate
        pulse = np.sin(phase)+.45*np.sin(phase*1.5)+.25*np.sin(3*phase)
        exhaust = noise(t,85,640)*(.24+.16*np.sin(phase*2))
        x = np.tanh(1.3*pulse)+exhaust+.07*noise(t,900,2100)
        x *= np.sin(np.pi*t/t[-1])**2
    elif i == 16:
        phase = tau*np.cumsum(580+124*np.sin(tau*2.2*t))/rate
        x = (.66*np.sin(phase)+.13*np.sin(2*phase)+.17*noise(t,280,810))*np.sin(np.pi*t/t[-1])**2
    elif i == 11:
        x = (.36*glide(t, 870, 490, 6)+noise(t, 820, 2100))*envelope(t, .04, 5)
    elif i == 12:
        x = (glide(t, 147, 73, 15)+.38*noise(t, 210, 1450))*env
        for f in [390, 628, 993]:
            x += .12*np.sin(tau*f*t)*envelope(t, .002, 15)
    elif i == 13:
        x = glide(t, 550, 335, 32)*envelope(t, .002, 42)
    elif i == 14:
        x = noise(t, 630, 3400)*(1+.65*np.sin(tau*17*t))*env
    else:
        x = glide(t, 300, 138, 18)*env
    write('fx'+str(i), x*envelope(t, .001, 0), .62)


if __name__ == '__main__':
    for i, session in enumerate(sessions):
        compose(i, session)
    for i in range(17):
        effect(i)
