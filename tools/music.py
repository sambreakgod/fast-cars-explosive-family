"""Original mono arcade loops and effects, synthesized with NumPy and ffmpeg."""
import subprocess, numpy as np
rng=np.random.default_rng(2000)
rate=22050
def write(name,x):
    subprocess.run(['ffmpeg','-loglevel','error','-y','-f','f32le','-ar',str(rate),'-ac','1','-i','-','-c:a','libvorbis','-q:a','4','audio/'+name+'.ogg'],input=np.tanh(x).astype('f').tobytes(),check=True)
def sin(f,t): return np.sin(2*np.pi*f*t)
for a,bpm in enumerate([112,122,130,136,118,144,164,154]):
    step=15/bpm
    song=np.zeros(round(128*step*rate))
    for n in range(128):
        t=np.arange(round(step*rate*4))/rate
        note=[0,0,3,-2,0,7,5,3][(n//16+a)%8]+[0,2,-3,4,-2,5,0,3][a]
        f=55*2**(note/12)
        h=n%16
        noise=rng.normal(size=len(t))
        x=noise*np.exp(-t*(38 if h%2 else 110))*.14
        if h in [0,3,7,10,14]: x+=1.4*sin(46+110*np.exp(-t*28),t)*np.exp(-t*14)
        if h in [4,12]: x+=(noise*.54+sin(177,t)*.48)*np.exp(-t*21)
        if h in [0,2,3,6,8,10,11,14]:
            x+=.52*sin(f,t)*np.exp(-t*6)
            x+=.27*np.tanh(4*(sin(2*f,t)+sin(3.005*f,t)+.25*sin(4*f,t)))*np.exp(-t*(7 if h%4 else 4))
        if h%4==2 or (n>63 and h%2):
            g=f*2**(([12,19,24,27,22,19,15,17][(n//2+a)%8])/12)*2
            x+=.19*(sin(g,t)+sin(g*1.007,t)+.3*sin(g*2,t))*np.exp(-t*8)
        # Palm-muted power chords, offbeat open hats and a half-time breakdown.
        if h in ([0,3,6,10,12,15] if n<96 else [0,6,10]):
            root=f*(1 if h!=15 else 2**(-2/12))
            strings=sum(sin(root*ratio,t) for ratio in (1,1.006,1.498,2,3.005))
            palm=np.exp(-t*(6 if h==0 else 19))
            x+=.41*np.tanh(strings*2.7)*palm+.22*sin(root,t)*palm
        if n%32 in (26,29,31):
            x+=.24*np.diff(noise,prepend=0)*np.exp(-t*13)
        if h in (0,8):
            x+=.52*sin(49+130*np.exp(-t*39),t)*np.exp(-t*12)
        song[(round(n*step*rate)+np.arange(len(t)))%len(song)]+=x
    write('track'+str(a),song+.17*np.roll(song,round(3*step*rate)))
for i in range(16):
    t=np.arange(int(.54*rate))/rate
    noise=rng.normal(size=len(t))
    f=310+71*i
    x=sin(f*(1+1.2*t+.08*sin(9+i,t)),t)*np.exp(-t*9)
    if i==8:
        x=(noise*.75+1.6*sin(54+92*np.exp(-t*22),t))*np.exp(-t*7)
        for j in range(4):
            u=np.maximum(0,t-.04*(j+1))
            x+=.4*sin(470+211*j,u)*np.exp(-u*22)
    if i==9: x=sin(660+330*(t>.09)+330*(t>.16),t)*np.exp(-t*6)
    if i==10:
        phase=np.cumsum(58+310*t-73*(t>.3))/rate
        x=.57*np.tanh(2*sin(1,phase)+sin(2,phase)+.7*sin(3,phase))
        x+=.12*noise*sin(21,t)*np.exp(-abs(t-.3)*16)
    if i==11: x=(noise*.25+sin(1450-800*t,t))*.4
    if i==12: x=(noise+sin(88,t))*.6*np.exp(-t*4)
    if i==13: x=sin(350+80*sin(11,t),t)*.5
    if i==14: x=noise*sin(17,t)*np.exp(-t*6)
    if i==15: x=sin(110+15*sin(9,t),t)+.3*sin(230,t)
    write('fx'+str(i),x*np.clip((.54-t)*16,0,1))
