"""Two alternate racing arrangements and a low, uneven big-block idle into kickdown."""
import numpy as np
from music import compose, envelope, noise, rate, tau, time, write

t = time(1.88)
rev = 1190 + 5100/(1+np.exp(-8*(t-.78))) - 1810/(1+np.exp(-65*(t-1.25)))
phase = tau*np.cumsum(rev*(1+.013*np.sin(t*34)+.009*np.sin(t*63)))/(60*rate)
combustion = sum(a*np.sin(phase*h) for a,h in [(1,1),(.69,2),(.43,4),(.23,6),(.19,8)])
air = noise(t,80,580)*(.33+.15*np.sin(4*phase))
gear = np.exp(-((t-1.25)/.056)**2)
engine = np.tanh(combustion+air)*(1-.76*gear)+gear*.18*noise(t,400,1400)
write('fx27',engine*envelope(t,.25,0)*np.clip((1.88-t)/.55,0,1),.6)
compose(13,(39,118,'ivIVivIi',[0,5,6,10,14],[3,12,7,14,10]))
compose(14,(31,141,'iiviIVIv',[0,3,7,8,11,14],[12,3,15,14,7]))
