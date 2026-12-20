"""Rear and side race sprites using the original collection's liveries."""
from PIL import Image, ImageDraw, ImageColor
import math
base = '0bebde ef32af e95b15 a144ff c1ef23 688199 ffad12 e92442 b4d9ff 2769ff 92cfff 47286f 89899f 403953 d0357a'.split()
colors = 'ff317d 19d9fa 9040fc 74ed36 ffc21a'.split()
ink,white,steel,red = '#0b0820','#fffadd','#8c9bd0','#ff2156'
def tone(code,k=1):
    return tuple(min(255,int(v*k)) for v in ImageColor.getrgb('#'+code))+(255,)

fleet = Image.open('art/collection.png').convert('RGBA')
side = Image.new('RGBA',(1920,336))
rear = Image.new('RGBA',(1440,336))
for i,stock in enumerate(base):
    for j,code in enumerate([stock]+colors):
        car = fleet.crop((128*i,0,128*(i+1),56))
        paint,mid,hi = [tone(code,k) for k in (1,.54,1.6)]
        if j:
            lut = {tone(stock,k):tone(code,k) for k in (1,.63,1.55)}
            car.putdata([lut.get(c,c) for c in car.getdata()])
        side.paste(car,(i*128,j*56))
        tile = Image.new('RGBA',(96,56))
        d = ImageDraw.Draw(tile)
        tall = i in (2,6,7,12,13,14)
        roof = 2 if tall else 6+i%3
        width = 25 if tall else 17+i%4
        for s in [-1,1]:
            x = 48+s*34
            d.rounded_rectangle((x-8,29,x+8,54),3,ink)
            for t in [-5,0,5]: d.line((x+t,43,x+t,51),'#302444',2)
            d.line((48+s*30,21,48+s*44,15),ink,4)
            d.line((x+s*5,14,x+s*11,14),paint,3)
        d.polygon([(4,42),(6,25),(15,20),(48-width,roof),(48+width,roof),(81,20),(90,25),(92,42),(83,50),(13,50)],ink)
        d.polygon([(8,41),(8,27),(18,21),(49-width,roof+2),(47+width,roof+2),(78,21),(88,27),(88,42),(78,46),(17,46)],mid)
        d.polygon([(19,21),(51-width,roof+3),(45+width,roof+3),(77,21)],'#25305f',ink)
        d.line((53-width,roof+4,43+width,roof+4),'#4796d2',2)
        for n in range(2+i%3):
            x=35+n*6
            d.line((x,19,x+5,roof+5),'#405289',2)
        d.line((38,19,58,19),red,2)
        d.polygon([(8,27),(19,22),(77,22),(88,27),(87,35),(9,35)],paint)
        d.line((14,24,82,24),hi,2)
        d.rectangle((9,28,86,36),ink)
        for s in [-1,1]:
            for n in range(3):
                x=48+s*(19+7*n)
                if i%3==0: d.ellipse((x-3,28,x+3,34),red)
                else: d.rectangle((x-3,29,x+2,31+i%3),red)
                d.line((x-2,30,x+1,30),white)
            x=48+s*28
            d.line((x-8,39,x+8,39),hi)
            for n in range(2 if tall else 1):
                k=x+s*6*n
                d.ellipse((k-3,42,k+3,48),steel)
                d.ellipse((k-2,43,k+2,47),ink)
        d.rectangle((38,32,58,40),ink)
        d.rectangle((40,33,56,38),white)
        for n in range(6): d.line((42+2*n,34,42+2*n,36+(n+i)%2),ink)
        for x in range(36,63,5): d.line((x,44,x,48),steel)
        if j==5:
            for x in [21,67]: d.polygon([(x,22),(x+5,22),(x+1,27),(x-3,27)],white)
        rear.paste(tile,(i*96,j*56))
side.save('art/custom.png')
rear.save('art/tail.png')

parts=Image.new('RGBA',(288,96))
for j,c in enumerate([steel,'#ffda4a','#ff4299']):
    for f in range(4):
        tile=Image.new('RGBA',(24,24))
        d=ImageDraw.Draw(tile)
        d.ellipse((0,0,23,23),ink)
        d.ellipse((3,3,20,20),'#302345',c,2)
        for n in range(5+j):
            a=(n+f*.25)*math.tau/(5+j)
            d.line((12,12,12+8*math.cos(a),12+8*math.sin(a)),c,2)
        d.rectangle((10,10,13,13),white)
        parts.paste(tile,((j*4+f)*24,0))
    d=ImageDraw.Draw(parts)
    x=j*96
    for p in (x+20,x+75): d.line((p,34-j*4,p,51),ink,5)
    d.rectangle((x+3,34-j*4,x+92,39-j*4),ink)
    d.line((x+5,35-j*4,x+90,35-j*4),c,2)
    for p in (x+4,x+91): d.line((p,33-j*4,p,42-j*4),c,4)
    d.polygon([(x+7,90),(x+21,58),(x+75,58),(x+89,90)],ink)
    for n in range(3):
        a=x+22+n*18
        d.polygon([(a,65),(a+12,73),(a,83),(a+8,83),(a+20,73),(a+8,65)],c)
parts.save('art/mods.png')
