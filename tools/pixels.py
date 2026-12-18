"""Bake the original low-res sprite atlases with Pillow. Run from project root."""
import random, math
from PIL import Image, ImageDraw, ImageFont, ImageColor
random.seed(7)
R=random.randint
ink='#0b0820'
white='#fffadd'
pink='#ff2074'
blue='#43ffff'
gold='#ffcf26'
def begin(w,h):
    global im,d
    im=Image.new('RGBA',(w,h))
    d=ImageDraw.Draw(im)
def rect(a,b,c,e,f): d.rectangle((a,b,c,e),f)
def line(p,c,w=1): d.line(p,c,w)
def poly(p,c): d.polygon(p,c)
def oval(p,c): d.ellipse(p,c)
def shade(c,k): return tuple(min(255,int(v*k)) for v in ImageColor.getrgb(c))
def atlas(n,w,h,fn,name):
    sheet=Image.new("RGBA",(w*n,h))
    for i in range(n):
        begin(w,h)
        fn(i)
        sheet.paste(im,(i*w,0))
    sheet.save("art/"+name+".png")
def car(i):
    c='#'+('0bebde ef32af e95b15 a144ff c1ef23 688199 ffad12 e92442 b4d9ff 2769ff 92cfff 47286f 89899f 403953 d0357a e8fafc'.split()[i])
    dark=shade(c,.47)
    hi=shade(c,1.6)
    heavy=i in (2,6,7,12,13,14)
    van=i in (6,15)
    beam=blue if i==15 else '#ff1947'
    for flip in range(2):
        # tyres, wing, roofline and chrome arch
        rect(3,20,10,35,ink)
        rect(6,7,9,12,ink)
        if not van:
            rect(3,2,24,6,ink)
            rect(4,2,24,3,c)
            rect(2,1,5,7,ink)
            rect(2,1,4,5,hi)
        poly([1,18,5,16,10,7,14,5,24,5,24,37,7,36,2,33,2,22],ink)
        poly([4,19,11,8,15,6,24,6,24,34,7,33,4,30],dark)
        poly([7,18,12,8,16,7,24,7,24,18],hi)
        y=15 if van else 10
        poly([8,19,13,y,24,y,24,20],ink)
        poly([10,18,14,y+1,24,y+1,24,17],'#292659')
        line([12,17,15,y+1,22,y+1],'#5576c4')
        rect(1,16,6,18,ink)
        rect(1,16,5,16,c)
        poly([4,20,10,18,24,19,24,28,4,26],c)
        line([4,23,8,19,16,19],hi)
        poly([8,25,16,20,14,23,21,21,14,26],gold if i%2 else white)
        rect(5,26,24,29,ink)
        poly([5,25,11,26,17,29,7,28],beam)
        line([6,26,10,27,12,27],white)
        rect(6,30,24,31,c)
        rect(8,31,13,32,ink)
        rect(16,31,24,34,ink)
        line([5,33,15,35,24,35],hi)
        if heavy:
            rect(1,21,4,31,ink)
            rect(1,22,3,28,'#8196b2')
            rect(2,22,3,24,white)
            rect(14,16,24,25,ink)
            rect(15,17,24,21,'#a0bad1')
            rect(16,17,24,17,white)
            rect(17,18,20,20,beam)
            for x in (16,19,22): rect(x,22,x+1,24,'#6c7191')
        if i in (1,3,5,11):
            line([5,28,3,33,11,36],c,2)
            line([10,18,15,9,23,9],hi)
            line([9,24,17,20,14,25,22,20],pink if i!=1 else blue,2)
        if i in (2,12):
            rect(2,24,8,30,ink)
            oval((3,25,7,29),gold)
            rect(4,26,6,28,white)
        if i in (7,13):
            for x in (1,4,7):
                rect(x,9,x+1,20,'#a7a6c8')
                rect(x,8,x+1,10,white)
            rect(1,25,7,34,ink)
            line([2,26,5,22,7,22],c,2)
        if i in (9,14):
            for k in (0,5,10): line([3,18+k,0,10+k],'#dde2ff',2)
        im.paste(im.transpose(Image.Transpose.FLIP_LEFT_RIGHT))
    if van:
        rect(16,6,31,12,ink)
        rect(17,7,30,11,blue if i==15 else pink)
        rect(23,7,24,11,white)
    if i==10: rect(22,19,25,25,'#0061ff')
    if i!=15:
        for x in range(18,31,4): poly([x,31,x+2,31,x+1,33],white)
atlas(16,48,40,car,'cars')
def hero(i):
    steel='#8393bd'
    skin='#ed894d'
    light='#ffc080'
    shadow='#a53736'
    suit=[gold,blue,pink][i]
    # boots, tank top, belt
    for x in [12,29]:
        poly([x,44,x+11,44,x+15,61,x+15,64,x-3,64],ink)
        rect(x+1,47,x+9,56,'#424571')
        rect(x+1,48,x+3,54,steel)
        rect(x,61,x+9,61,'#69649a')
    poly([6,34,15,29,38,29,45,36,38,51,14,51],ink)
    poly([12,35,19,31,37,31,29,44,16,44],'#393251')
    rect(15,47,37,48,shadow)
    rect(22,46,27,49,suit)
    for x,y,r,c in [(11,36,8,skin),(8,42,7,skin),(27,25,8,skin),(40,36,9,steel),(44,45,7,steel)]:
        oval((x-r,y-r,x+r,y+r),ink)
        oval((x-r+1,y-r+1,x+r-1,y+r-1),shadow if c==skin else '#3a395d')
        oval((x-r+1,y-r+1,x+r-3,y+r-4),c)
        line([x-r+3,y-r+4,x-1,y-r+2,x+1,y-r+2],light if c==skin else white,2)
    for y in [39,43,47]: line([38,y,48,y-3],ink,2)
    rect(39,32,44,35,ink)
    rect(40,33,43,34,blue)
    rect(19,24,34,27,ink)
    line([20,25,25,26,29,25],pink)
    line([22,29,26,29],white)
    # Michelle's flowing hair, goggles, racing suit and boots
    poly([18,5,13,0,6,2,4,10,0,13,6,13,1,18,12,16,10,22,21,15],ink)
    poly([14,5,8,2,6,10,2,12,9,11,5,16,16,11],'#8c24d9')
    line([7,8,9,4,13,4],pink)
    oval((10,2,21,14),ink)
    oval((12,4,20,12),light)
    rect(12,6,21,8,ink)
    rect(16,6,18,7,blue)
    rect(17,10,19,10,pink)
    poly([11,12,19,12,24,20,18,25,18,37,11,37,7,25],ink)
    poly([12,13,17,13,22,20,16,24,16,32,12,32,9,24],suit)
    line([13,14,11,22,14,24,14,30],white)
    line([18,16,23,13,27,7],ink,5)
    line([18,16,23,13,27,7],suit,3)
    rect(26,5,29,9,light)
atlas(3,52,66,hero,'heroes')
colors=['#2785ff',pink,gold,'#7bd012','#a060eb',blue,'#ff7720','#ed2345']
def baby(i):
    c=colors[i]
    poly([6,7,0,11,2,5,9,5],pink)
    oval((4,7,12,14),ink)
    rect(6,9,10,13,c)
    rect(8,10,9,11,white)
    oval((3,0,14,10),ink)
    oval((4,1,13,9),'#ffac64')
    rect(5,2,12,4,c)
    rect(5,4,14,6,ink)
    for x in (6,11): rect(x,4,x+1,5,white)
    rect(8,8,9+i%3,8,ink)
    if i%2: line([7,0,10,3,13,0],gold)
    if i>3: rect(4,6,5,8,c)
    rect(12,9,14,11,'#ffbd84')
    if i==1:
        oval((0,3,6,9),'#ffc476')
        rect(0,4,5,6,pink)
        rect(2,5,3,5,ink)
    if i==2:
        oval((3,8,13,15),gold)
        rect(6,11,10,12,white)
        rect(3,4,14,5,ink)
    if i==3: line([2,2,6,0,11,0,15,2],c,2)
    if i==4:
        for y in [2,5,8]: line([0,y,4,y],blue)
    if i==5:
        rect(5,6,6,9,blue)
        oval((8,7,11,10),ink)
    if i==6: oval((6,0,11,3),gold)
    if i==7:
        rect(3,3,14,8,ink)
        rect(5,4,12,6,'#87fe2d')
        rect(7,4,8,6,white)
atlas(8,16,16,baby,'babies')
begin(16,16)
baby(0)
im.resize((128,128),0).save('art/icon.png')
def blast(i):
    for j in range(19):
        a=j*2.4
        r=(i+1)*(1+j%4)*.67
        x,y=int(32+r*math.sin(a)),int(32+r*math.cos(a)-i*.8)
        b=int((3+j%6)*math.sin((i+1)*.34)*1.65)+1
        for k,c in enumerate(['#682051','#fc3b16','#ff9f0d','#ffed56',white] if i<5 else [ink,'#53395b','#956177']):
            t=b-k*2
            if t>0: oval((x-t,y-t-k,x+t,y+t-k),c)
atlas(9,64,64,blast,'blast')
def city(i):
    accent=[pink,'#79bcff','#ff3867','#ff832b','#31ffbb'][i]
    for y in range(180):
        rect(0,y,679,y,shade(accent,.09+.72*min(y/90,1)**2)[:2]+(54+min(y,90),))
    for j in range(130):
        x,y=R(0,678),R(1,65)
        rect(x,y,x,y,white)
    for r in range(32,0,-1):
        oval((386-r,55-r,386+r,55+r),shade(accent,.5) if r>24 else '#ffdc96')
    for y in range(54,79,4): rect(361,y,410,y,accent)
    for z in range(3):
        x=0
        while x<680:
            w=R(10,30)
            y=R(18,68)+z*13+(16 if 215<x<430 else 0)
            c=['#45226b','#25164b','#100e2b'][z]
            rect(x,y,x+w,179,c)
            rect(x+2,y-4,x+w-5,y,c)
            line([x,y,x+w,y],accent)
            if R(0,3)==0:
                rect(x+4,y-15,x+5,y,c)
                rect(x+4,y-16,x+5,y-15,pink)
            for u in range(x+2,x+w-2,4):
                for v in range(y+3,163,5):
                    if R(0,4)<2: rect(u,v,u+1,v+1,random.choice([accent,blue,'#704284',gold]))
            if i==2 or i==4:
                rect(x,y,x+2,y+21,accent)
                for v in range(y+2,y+21,4): rect(x,v,x+2,v,ink)
            x+=w+1
    if i==1:
        rect(96,42,112,142,'#392e48')
        poly([94,42,104,9,114,42],ink)
        oval((97,44,111,58),gold)
        line([104,47,104,51,108,53],ink)
    for x in [42,126,534,602]:
        y=R(48,86)
        if i==0:
            line([x+12,158,x+4,y+18,x,y],ink,5)
            for a in range(-3,4):
                for n in range(22):
                    u=x+int(n*math.sin(a))
                    v=y+int(n*n*.04-n*math.cos(a))
                    line([u,v,u-2,v+R(3,8)],ink,2)
        elif i==3:
            poly([x-21,y,x,y-14,x+21,y,x,y+14],gold)
            poly([x-18,y,x,y-12,x+18,y,x,y+12],pink)
            d.text((x-9,y-6),'777',white)
        elif i==4:
            for k in range(5): line([x+k*5,26,x+k*5,143],shade(blue,.55))
atlas(5,680,180,city,'cities')
begin(640,290)
for y in range(78,290):
    t=(y-78)/212
    a=int(198-190*t)
    if y>=174:
        rect(0,y,639,y,'#130f30')
        for u in range(0,640,16):
            if y%14<5: rect(u,y,u+7,y,random.choice(['#453569','#2f2043','#74165c']))
    rect(a,y,639-a,y,'#242042')
    for k in range(18):
        x=R(a,639-a)
        rect(x,y,x+R(0,3),y,random.choice(['#292747','#201b3b']))
    for s in [-1,1]:
        for w,c in [(22,'#464467'),(18,ink),(14,'#8882ad'),(10,'#343252'),(7,pink),(4,ink),(1,'#ffb938')]:
            x=320+s*(320-a+w)
            rect(x-w//3,y,x+w//3,y,c)
        if int(30*math.log(1+t*4))%3==0:
            x=320+s*(320-a+11)
            rect(x-2,y,x+2,y,white)
    for k in range(1,6):
        x=int(a+(320-a)*k/3)
        if k==3:
            for off in [-2,2]: rect(x+off,y,x+off,y,'#ae704c')
        elif int(6*math.log(1+t*5))%2==0: rect(x,y,x+int(2*t),y,'#8988ab')
    if 222<=y<233:
        for x in range(80,567,16): rect(x,y,x+8,y,'#4a4363')
for x in range(0,640,32):
    rect(x,277,x+31,289,ink)
    rect(x,278,x+30,280,'#82779b')
    poly([x,289,x+10,281,x+22,281,x+12,289],gold)
im.save('art/road.png')
# Slanted two-tone chrome cabinet logo
begin(300,86)
for title,w,h,y,colors in [('FAST CARS',268,42,6,['#ffffff','#91ffff','#1784e7','#252466','#639aff','#f3feff']),('EXPLOSIVE FAMILY',266,19,57,['#ffffa3','#ffb623','#ff4c0e','#ff2860'])]:
    font=ImageFont.truetype('art/font.ttf',64)
    mask=Image.new('L',(1000,100))
    ImageDraw.Draw(mask).text((0,0),title,font=font,fill=255)
    mask=mask.crop(mask.getbbox()).resize((w,h),0)
    for r,off,c in [(4,4,'#fa1679'),(4,2,ink),(2,0,'#270f53'),(1,0,white)]:
        for a in range(-r,r+1):
            for b in range(-r,r+1):
                im.paste(c,(10+a,y+b+off,10+w+a,y+b+off+h),mask)
    for j in range(h):
        f=j*(len(colors)-1)/h
        k=int(f)
        rgb=tuple(int(u+(v-u)*(f-k)) for u,v in zip(ImageColor.getrgb(colors[k]),ImageColor.getrgb(colors[k+1])))
        im.paste(rgb,(10,y+j,10+w,y+j+1),mask.crop((0,j,w,j+1)))
im.transform(im.size,Image.Transform.AFFINE,(1,.2,-16,0,1,0)).save('art/logo.png')
