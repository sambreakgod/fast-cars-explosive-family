"""Generate the three World Tour panoramas, freeways and vehicle liveries."""
import random
import math
from PIL import Image, ImageDraw, ImageColor

random.seed(140)
R=random.randint
sky=Image.new('RGBA',(2040,180))
road=Image.new('RGBA',(1920,290))
cars=Image.open('art/cars.png').convert('RGBA')
fleet=Image.new('RGBA',(768,120))
ink='#0d0823'
schemes=[
 ('#241057','#ff518d','#32ffed','#ff358f','#161a3c','#4b357a'),
 ('#402461','#ff944e','#fff187','#ffb434','#2c1831','#824535'),
 ('#290d3c','#ff410a','#ffdc45','#fa2654','#1d102a','#8d1741')]
def mix(a,b,t):
    return tuple(int(x+(y-x)*t) for x,y in zip(ImageColor.getrgb(a),ImageColor.getrgb(b)))
for i,(top,horizon,lamp,edge,base,dim) in enumerate(schemes):
    img=Image.new('RGBA',(680,180))
    d=ImageDraw.Draw(img)
    def rect(x,y,w,h,c):
        d.rectangle((x,y,x+w-1,y+h-1),fill=c)
    for y in range(180):
        rect(0,y,680,1,mix(top,horizon,min(1,(y//2)*2/84)))
    for _ in range(180): rect(R(0,679),R(0,65),1,1,lamp)
    for y in range(-32,32):
        w=int(math.sqrt(1024-y*y))
        if w and (y<0 or y%5>0):
            rect(338-w,61+y,w*2,1,mix('#fffbad',edge,(y+32)/64))
    for layer in range(2):
        x=-5
        while x<680:
            h=R(9,37)+max(0,abs(x-340)-110)//7
            y=92+layer*14-h
            w=R(9,32)
            if i==2:
                points=[(x-w,119),(x+3,y+9),(x+10,y),(x+19,y+1),(x+2*w,120)]
                d.polygon(points,dim if layer==0 else base)
                if layer:
                    d.line([(x+10,y),(x+6,y+9),(x+8,y+14),(x-7,113)],edge,2)
                    rect(x+10,y,8,2,lamp)
            else:
                rect(x,y,w,h,dim if layer==0 else base)
                rect(x,y,2,h,edge if layer else top)
                rect(x,y,w,2,lamp if layer else edge)
                if i: rect(x+3,y-7,2,7,base)
                for u in range(x+4,x+w-2,4):
                    for v in range(y+4,y+h,5):
                        if R(0,3): rect(u,v,2,2,random.choice([edge,dim,lamp,top]))
            x+=w+R(0,3)
    for y in range(103,180):
        rect(0,y,680,1,mix(dim,base,(y-103)/77))
        for n in range(27):
            x=R(0,670)
            rect(x,y,R(2,14),1,random.choice([lamp,edge,top,dim]) if i!=1 else horizon)
    for x in [44,128,538,618]:
        if i==0:
            y=R(57,88)
            d.line([(x+9,162),(x-4,115),(x,y)],ink,6)
            for j in range(12):
                a=math.tau*j/12
                for k in range(20):
                    px=x+int(math.cos(a)*k*1.7)
                    py=y+int(math.sin(a)*k+k*k*.03)
                    rect(px,py,4,2+(19-k)%5,ink)
                    if k%3==0: rect(px,py,3,1,lamp)
        if i==1:
            for j in range(10):
                w=4+j*4
                y=32+j*10
                rect(x-w//2,y,w,12,base)
                rect(x-w//2,y,w,2,lamp)
                for u in range(1,w,5): rect(x-w//2+u,y+3,1,6,edge)
            rect(x,8,1,29,lamp)
            rect(x-30,132,60,8,ink)
            rect(x-30,133,60,2,lamp)
        if i==2:
            d.polygon([(x-42,168),(x-10,59),(x+11,59),(x+33,168)],ink)
            for j in range(5):
                xx=x+R(-10,10)
                for y in range(60,166):
                    xx+=R(-1,1)
                    rect(xx,y,3,1,edge if j%2 else horizon)
            rect(x-9,57,19,4,lamp)
            for j in range(34): rect(x+R(-15,15),R(29,55),2,2,random.choice([edge,lamp]))
    sky.paste(img,(680*i,0))
    img=Image.new('RGBA',(640,290))
    d=ImageDraw.Draw(img)
    for y in range(78,290):
        t=(y-78)/212
        a=int(198-190*t)
        if y>=158:
            rect(0,y,640,1,dim if i==1 else base)
            for j in range(19): rect(R(0,639),y,R(4,16),1,random.choice([ink,dim,edge]))
        rect(a,y,640-2*a,1,mix(base,ink,.04+.41*t))
        for j in range(18): rect(R(a,638-a),y,R(1,4),1,mix(base,dim,.25))
        for side in [-1,1]:
            x=320+side*(320-a)
            rect(x-14,y,28,1,ink)
            for offset,col in [(0,lamp),(5,dim),(8,edge),(13,edge if y%13<7 else lamp)]:
                rect(x+side*offset,y,3,1,col)
            if i==0 and R(0,1): rect(x-side*23,y,R(3,12),1,dim)
        for k in range(-2,3):
            x=int(320+(320-a)*k/3)
            if k==0:
                for off in (-2,2): rect(x+off,y,1,1,edge)
            elif int(7*math.log(1+5*t))%2: rect(x,y,1+int(2*t),1,mix(dim,lamp,.58))
        if 222<=y<232:
            for x in range(80,568,16): rect(x,y,8,1,mix(base,dim,.52))
    rect(0,277,640,13,ink)
    for x in range(0,640,24):
        rect(x,278,22,2,dim)
        d.polygon([(x,288),(x+7,281),(x+16,281),(x+9,288)],lamp)
    road.paste(img,(640*i,0))
    src=cars.copy()
    for x in range(720):
        for y in range(40):
            r,g,b,a=src.getpixel((x,y))
            if a and max(r,g,b)-min(r,g,b)>62 and max(r,g,b)>120:
                src.putpixel((x,y),(*mix(base,edge if i!=1 else lamp,max(r,g,b)/255),a))
    d=ImageDraw.Draw(src)
    for n in range(15):
        x=48*n+24
        for sign in [-1,1]:
            if i==2:
                d.polygon([(x+sign*13,16),(x+sign*21,3),(x+sign*20,14)],edge)
                d.line([(x+sign*13,16),(x+sign*21,3)],lamp,2)
            else:
                d.line([(x+sign*5,17),(x+sign*8,26),(x+sign*14,28)],lamp,2)
    fleet.paste(src,(0,i*40))
sky.save('art/tour.png')
road.save('art/tour_road.png')
fleet.save('art/tour_cars.png')
