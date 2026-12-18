"""Original four-frame lab and Midnight suit sprites plus six launch cues."""
from PIL import Image, ImageDraw
import numpy as np
from music import write, time, envelope, glide, tau, noise

sheet = Image.new("RGBA",(96,128))
ink,white,gold,pink,cyan = '#100c2a','#fff6ea','#ffd34a','#fa3763','#55f7ff'
for suit in range(2):
    for i,accent in enumerate([pink,'#9956ef','#ee5ac2',gold,cyan,'#74d042']):
        for frame in range(4):
            tile=Image.new("RGBA",(16,16))
            d=ImageDraw.Draw(tile)
            def rect(a,b,c,e,col):
                d.rectangle((a,b,c,e),col)
            dy=[0,1,0,-1][frame]
            skin=['#ffbc89','#df905c','#ac6048','#ffbe91','#f8b889','#ce774a'][i]
            cloth = '#30245d' if suit else accent
            d.polygon([(7,7),(0,8-dy),(0,13+dy),(5,12),(7,15)],gold if suit else pink)
            rect(4,9,12,14,ink)
            rect(5,10,11,13,cloth)
            rect(6,14,7,15,ink);rect(10,14,11,15,ink)
            rect(8,11,9,12,cyan if suit else white)
            rect(12,9+dy,14,11+dy,ink);rect(13,9+dy,14,10+dy,skin)
            d.ellipse((3,0,14,10),ink)
            d.ellipse((4,1,13,9),skin)
            rect(5,3,12,4,cloth)
            rect(4,4,14,6,ink)
            for x in (6,11): rect(x,5,x+1,5+(frame!=2),gold if suit else white)
            rect(8,8,10,8,ink)
            if i==0:
                for x in (1,12):
                    rect(x,1,x+2,3,pink);rect(x,0,x+2,1,white)
                rect(1,3,14,3,pink)
                d.ellipse((0,5,4,9),gold)
            if i==1:
                d.ellipse((3,0,13,4),accent)
                rect(6,1,11,2,ink)
                d.arc((0,1+dy,15,12+dy),8,149,cyan)
            if i==2:
                for x,y in [(2,2),(4,0),(7,0),(10,0),(12,2)]:
                    d.ellipse((x-1,y,x+2,y+3),ink)
                for x in range(4,14,3): rect(x,4,x+1,5,[cyan,gold,pink][(x+frame)%3])
                rect(8,8,11,8,white)
            if i==3:
                d.polygon([(6,0),(11,0),(8,2),(12,2),(7,5),(8,3),(5,3)],gold)
                d.line([(2,3),(0,7+dy),(3,6),(1,11)],cyan)
            if i==4:
                d.polygon([(3,4),(3,0),(7,3),(9,0),(11,3),(14,0),(14,4)],cyan)
                rect(6,2,7,3,white);rect(13,6,13,8,cyan)
            if i==5:
                rect(4,1,12,3,cloth);rect(2,3,14,3,pink)
                rect(0,2+dy,3,3+dy,pink)
                rect(1,7,3,12,ink);rect(2,8,3,11,'#8890ac');rect(2,12,3,12+frame%2,gold)
            if suit: rect(5,13,11,13,gold)
            sheet.paste(tile,(i*16,(frame+4*suit)*16))
sheet.save("art/lab.png")

for i in range(6):
    t=time(.41)
    if i==0: x=glide(t,185,535,8)*(.6+.35*np.sin(tau*13*t))
    if i==1: x=glide(t,208,49,10)+.22*noise(t,80,400)
    if i==2: x=sum(np.sin(tau*f*t)*envelope(np.maximum(t-j*.067,0),.005,12) for j,f in enumerate([330,415,494]))
    if i==3: x=.45*noise(t,550,2900)+glide(t,530,133,22)*np.sin(81*t)
    if i==4: x=sum(np.sin(tau*f*t) for f in (660,991,1320))*.3
    if i==5: x=(noise(t,170,1290)+glide(t,110,275,5))*(.68+.32*np.cos(tau*10*t))
    write('fx'+str(17+i),x*envelope(t,.009,6),.52)

# Two sets of eight poses derived from the project's own Sunset sprites.
heroes = Image.open("art/heroes.png").convert("RGBA").crop((0,0,640,86))
paints = Image.new("RGBA",(640,172))
for variant,colors in enumerate([
    [(60,255,203),(14,138,135),(234,247,255),(48,88,127),(38,181,202)],
    [(255,53,97),(147,36,83),(255,182,44),(112,50,69),(255,88,24)]]):
    palette = dict(zip([(255,207,38),(140,113,20),(150,171,215),(66,64,105),(165,51,219)],colors))
    pose=heroes.copy()
    pose.putdata([(*palette.get((r,g,b),(r,g,b)),a) for r,g,b,a in heroes.getdata()])
    paints.paste(pose,(0,variant*86))
paints.save("art/paints.png")
