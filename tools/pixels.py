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
    columns=n if n*w<=4096 else n//2
    sheet=Image.new("RGBA",(w*columns,h*math.ceil(n/columns)))
    for i in range(n):
        begin(w,h)
        fn(i)
        sheet.paste(im,((i%columns)*w,(i//columns)*h))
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
    # Splitter fins, sponsor-free hood liveries and rival-specific hardware.
    if i in (0,1,3,4,9,10,11):
        for left in [True, False]:
            if i in (0,4,10):
                poly([8,24,14,19,19,19,15,21,20,21,12,25,14,23],pink if i==0 else '#2365ff')
                line([5,22,8,19,12,18],white)
            if i in (3,9,11):
                line([10,6,3,6,0,0],hi,2)
                line([9,19,16,24,13,20,19,24],gold)
            rect(3,29,5,33,ink)
            line([3,32,7,35,14,35],c)
            im.paste(im.transpose(Image.Transpose.FLIP_LEFT_RIGHT))
    if i==8:
        for x in range(10,39,4):
            line([x,21,x-2,25],white,2)
        line([5,32,24,35,43,32],blue,2)
    if i in (2,7,12,13,14):
        for x in (5,36):
            rect(x,3,x+5,7,ink)
            rect(x+1,4,x+4,5,'#deefff')
            rect(x+1,6,x+3,16,'#706984')
            line([x+3,7,x+3,15],white)
        for x in (16,22,28):
            oval((x,16,x+4,20),white)
            oval((x+1,17,x+3,19),pink)
    if i==10: rect(22,19,25,25,'#0061ff')
    if i!=15:
        for side in [-1,1]:
            x=23+side*19
            if i in (3,4,9,10,11):
                line([x,14,x+side*4,0,x-side*5,6],ink,3)
                line([x,12,x+side*3,2],hi,2)
            if i in (2,6,12,14):
                rect(x-3,20,x+3,34,ink)
                for y in range(20,34,3): line([x-2,y,x+2,y+1],'#73679c',2)
            if i in (0,1,3,5,8):
                line([x,22,x-side*8,24,x-side*3,20,x-side*11,22],[pink,blue,gold][i%3])
        if i==1: line([10,3,22,0,38,3],white,2)
        if i==4: line([23,5,19,10,25,9,20,16],gold,2)
    if i!=15:
        # Splitters, rivets and vents catch the passing street lights.
        for x in [7,33]:
            line([x,27,x+5,26],ink,2)
            line([x,28,x+4,27],'#aea6cc')
            rect(x+2,33,x+3,33,white)
        line([9,36,20,37,28,37,38,36],ink,2)
        line([12,36,20,36],blue)
        line([27,36,35,36],pink)
        for x in range(18,31,4): poly([x,31,x+2,31,x+1,33],white)
atlas(16,48,40,car,'cars')
def hero(frame):
    # Eight poses per costume: breathing, stepping, release, follow-through.
    outfit, pose = divmod(frame, 8)
    suit=[gold,blue,pink,'#ff5216','#9fff37','#e1eeff','#32ffb6'][outfit]
    steel=['#96abd7','#5cf4ff','#faa4ff','#ff8834','#70fb99','#ba76ff','#ff497d'][outfit]
    skin='#f89552'
    light='#ffce88'
    shadow='#a93936'
    steelshade='#424069'
    bob=[0,-1,-2,0,-2,-3,-1,1][pose]
    stride=[0,0,6,0,-6,0,0,0][pose]
    def joint(x,y,r,cyber=False):
        base,mid,hi=(steelshade,steel,white) if cyber else (shadow,skin,light)
        oval((x-r,y-r,x+r,y+r),ink)
        oval((x-r+1,y-r+1,x+r-1,y+r-1),base)
        oval((x-r+2,y-r+1,x+r-2,y+r-4),mid)
        line([x-r+3,y,x-r+4,y-r+4,x-1,y-r+2,x+2,y-r+2],hi,2)
        line([x+2,y+r-1,x+r-1,y+2],blue if cyber else pink)
    for side in [-1,1]:
        x=37+side*10
        toe=x+side*5+stride*side
        y=84-max(0,side*stride)
        line([x,59,toe,y-5],ink,15)
        line([x,62,toe,y-7],'#39355e',11)
        line([x+4,63,toe+4,y-7],'#65619b',2)
        rect(toe-6,y-9,toe+6,y,ink)
        rect(toe-6,y-9,toe+5,y-8,steelshade)
        rect(toe-7,y-3,toe+8,y,ink)
        rect(toe-5,y-4,toe+5,y-3,steelshade)
        rect(toe-5,y-2,toe+7,y-2,steel)
    # Tank, rib highlights, belt and buckle.
    poly([12,47,25,39,51,38,63,48,52,65,22,65],ink)
    poly([17,47,24,41,50,39,55,46,48,60,25,59],'#30284a')
    poly([23,43,49,40,44,49,34,51,28,48],shadow)
    poly([25,43,46,41,42,47,34,49],skin)
    line([27,54,42,51,48,46],'#59456e',2)
    rect(23,61,50,64,ink)
    rect(24,61,49,62,shadow)
    rect(33,60,41,64,suit)
    rect(35,61,39,63,ink)
    # Shoulder, forearm, gauntlet and chrome knuckles.
    joint(17,46+bob,10)
    joint(11,55+bob,9)
    joint(15,60+bob,6)
    for x in range(12,19,2): line([x,60+bob,x,63+bob],shadow)
    elbow,hand=[((61,56),(57,65)),((61,55),(56,64)),((61,52),(63,60)),
                ((62,56),(57,65)),((57,57),(49,61)),((65,37),(61,22)),
                ((66,43),(70,34)),((63,51),(69,53))][pose]
    line([(53,45),elbow,hand],ink,17)
    line([(53,45),elbow,hand],steelshade,13)
    joint(54,44+bob,11,True)
    joint(*elbow,8,True)
    joint(*hand,7,True)
    for j in range(-4,5,3):
        line([hand[0]+j,hand[1]-2,hand[0]+j-1,hand[1]+3],ink)
    rect(49,42+bob,58,46+bob,ink)
    rect(50,43+bob,56,44+bob,blue)
    # Tin, mirrored visor and jaw.
    y=33+bob
    joint(38,y,10)
    poly([31,y,46,y,44,y+10,37,y+12,32,y+9],ink)
    poly([32,y,45,y,43,y+9,37,y+10,33,y+8],skin)
    rect(30,y-1,47,y+3,ink)
    for x in [32,40]:
        line([x,y,x+5,y,x+2,y+2],pink)
        rect(x+1,y,x+2,y,white)
    line([37,y+6,43,y+5],ink,2)
    line([38,y+6,42,y+5],white)
    line([31,y-4,34,y-7,39,y-8],light)
    line([34,y+8,37,y+10,42,y+9],shadow)
    if pose in (5,6):
        oval((36,y+4,44,y+9),ink)
        rect(38,y+5,42,y+5,white)
        line([38,y+8,41,y+8],pink)
    for j in range(3):
        rect(50+j*3,46+bob,51+j*3,47+bob,blue if pose>=5 else white)
    # Michelle, windblown hair, flight goggles, racing jacket and boots.
    y=14+bob
    tail=3 if pose in (1,2,5) else 0
    poly([20,y-8,10,y-5,7,y+4,1,y+10-tail,9,y+10,3,y+17-tail,15,y+14,11,y+20,24,y+12],ink)
    poly([18,y-7,11,y-4,9,y+5,4,y+9-tail,12,y+8,7,y+14-tail,17,y+11,15,y+16,21,y+9],'#831ab4')
    line([6,y+9-tail,10,y+4,12,y-3,17,y-6],pink)
    line([9,y+12-tail,15,y+8,16,y+5],'#d163ff')
    poly([15,y+4,25,y+4,31,y+15,25,y+22,25,y+35,16,y+35,17,y+22,13,y+17],ink)
    poly([17,y+5,24,y+6,29,y+15,23,y+21,23,y+30,18,y+30,19,y+21,15,y+16],suit)
    line([19,y+7,16,y+15,21,y+21,20,y+29],white,2)
    line([16,y+18,22,y+19,26,y+17],shade(suit,.55))
    rect(17,y+31,26,y+34,ink)
    rect(18,y+32,24,y+32,steel)
    line([24,y+9,31,y+6,37,y-1],ink,6)
    line([24,y+9,31,y+6,37,y-1],suit,4)
    oval((35,y-5,40,y+1),light)
    oval((12,y-8,27,y+7),ink)
    oval((15,y-6,26,y+5),light)
    line([13,y-2,18,y-7,25,y-7,27,y-4],'#a533db',3)
    rect(15,y-2,27,y+1,ink)
    rect(18,y-2,20,y,blue)
    rect(24,y-2,25,y,blue)
    line([21,y+3,24,y+3],pink)
    line([14,y-4,17,y-6,22,y-6],'#fb90ff')
    rect(18,y-2,19,y-2,white)
    if pose in (5,6,7):
        oval((20,y+2,24,y+5),ink)
        rect(21,y+3,23,y+3,white)
    if outfit>=3:
        y=33+bob
        line([30,y-4,40,y-6,46,y-5],suit,3)
        line([27,55,32,52,36,56,43,52],suit,2)
        if outfit==3:
            poly([30,y-5,21,y-9,23,y-5,18,y-3,30,y-3],suit)
            line([41,57,46,51,43,56,48,54],gold)
        else:
            line([29,y+1,29,y-6,37,y-10,46,y-7,47,y],steel,3)
            line([30,y-2,44,y-2],ink,3)
            rect(35,y-2,44,y-1,suit)
    if outfit==6:
        line([28,52,35,57,48,48],suit,3)
        line([12,13+bob,5,9+bob,7,17+bob],suit,3)
        line([43,28+bob,51,24+bob,49,31+bob],steel,3)
    for x in [24,30,44,49]:
        rect(x,61,x+1,62,white)
    line([26,66,31,68,34,68],steel)
    line([10,45+bob,14,42+bob,18,42+bob],light)
    line([52,39+bob,55,38+bob,60,41+bob],white)
atlas(56,80,86,hero,'heroes')
baby_colors=['#2785ff',pink,gold,'#7bd012','#a060eb',blue,'#ff7720','#ed2345']
def baby(i):
    c=baby_colors[i]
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
im.resize((192,192),0).save("tools/app-icon.png")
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
def motorway(area):
    asphalt=['#242042','#252f46','#331944','#412339','#101d32'][area]
    edge=[pink,blue,'#ff3968','#ff8e30','#30ffaf'][area]
    paint=[gold,white,'#ff79d7','#ffa52c',blue][area]
    mark=['#8988ab','#cccce2','#a674bd','#ce9273','#2cdead'][area]
    for y in range(78,290):
        t=(y-78)/212
        a=int(198-190*t)
        if y>=174:
            rect(0,y,639,y,'#130f30')
            for u in range(0,640,16):
                if y%14<5: rect(u,y,u+7,y,random.choice(['#453569','#2f2043','#74165c']))
        rect(a,y,639-a,y,asphalt)
        for k in range(18):
            x=R(a,639-a)
            rect(x,y,x+R(0,3),y,shade(asphalt,random.choice([.87,1.1])))
        if area==1:
            for x in (a+24,614-a):
                if R(0,3): rect(x-R(1,12),y,x+R(1,8),y,'#475479')
        if area==2 and y%23 in (1,2):
            for x in (a+18,600-a): rect(x,y,x+21,y,edge)
        if area==3 and y%20<10:
            for x in (a+8,623-a): rect(x,y,x+8,y,'#864733')
        if area==4:
            if int(15*math.log(1+4*t))%2==0 and y%3==0:
                rect(a,y,639-a,y,'#1c4357')
            for n in range(-5,6,2):
                x=int(320+(320-a)*n/6)
                rect(x,y,x,y,'#164356')
        for s in [-1,1]:
            for w,c in [(22,'#464467'),(18,ink),(14,'#8882ad'),(10,'#343252'),(7,edge),(4,ink),(1,paint)]:
                x=320+s*(320-a+w)
                rect(x-w//3,y,x+w//3,y,c)
            if int(30*math.log(1+t*4))%3==0:
                x=320+s*(320-a+11)
                rect(x-2,y,x+2,y,white)
        for k in range(1,6):
            x=int(a+(320-a)*k/3)
            if k==3:
                for off in [-2,2]: rect(x+off,y,x+off,y,paint)
            elif int(6*math.log(1+t*5))%2==0: rect(x,y,x+int(2*t),y,mark)
        if 222<=y<233:
            for x in range(80,567,16): rect(x,y,x+8,y,'#4a4363')
    for x in range(0,640,32):
        rect(x,277,x+31,289,ink)
        rect(x,278,x+30,280,'#82779b')
        poly([x,289,x+10,281,x+22,281,x+12,289],paint)
atlas(5,640,290,motorway,'road')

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

def wreckage(i):
    if i==0:
        for r,c in [(7,ink),(6,'#34314f'),(5,ink),(4,'#c9d9ef'),(3,'#393756'),(1,white)]:
            oval((8-r,8-r,8+r,8+r),c)
        for a in range(5):
            line([8,8,8+round(5*math.cos(1.257*a)),8+round(5*math.sin(1.257*a))],white)
    elif i==1:
        poly([0,6,13,2,15,10,4,13],ink)
        poly([2,6,12,4,13,9,4,11],pink)
        line([2,6,12,4],white)
        line([6,10,10,5,8,9,12,6],gold)
    else:
        line([2,2,6,11,14,12],ink,6)
        line([2,2,6,11,14,12],'#9eabca',4)
        line([3,2,7,10,14,11],white)
        rect(12,9,15,13,ink)
        rect(13,10,14,13,'#645776')
atlas(3,16,16,wreckage,'scrap')

def district(index):
    side, i = divmod(index,5)
    accent=[pink,'#87aaff','#fc28b9',gold,'#15ffc9'][i]
    # Rooftop water tanks, lit windows and elevated train guideway.
    for x in range(0,164,22):
        y=R(35,66)
        rect(x,y,x+20,157,ink)
        rect(x+1,y+1,x+3,150,'#30214b')
        for v in range(y+5,150,7):
            for u in range(x+6,x+20,5):
                rect(u,v,u+2,v+2,random.choice(['#331b44','#59245e',shade(accent,.65)]))
        if x%44==0:
            rect(x+4,y-10,x+15,y-2,ink)
            poly([x+2,y-10,x+9,y-15,x+17,y-10],ink)
            line([x+4,y-9,x+4,y-4],'#6f579e')
    rect(0,69,163,76,ink)
    rect(0,69,163,70,'#60497d')
    for x in range(0,164,10): line([x,76,x+7,70],'#343156',2)
    for x in (8,69,134): rect(x,77,x+7,148,ink)
    # Rooftop sign.
    if side: accent = blue
    offset=84 if side else 0
    for x in (19+offset,58+offset):
        rect(x,18,x+2,57,ink)
        rect(x,18,x,55,'#604772')
    rect(offset+5,9,offset+74,38,ink)
    d.rectangle((offset+6,10,offset+73,36),outline=shade(accent,.6))
    d.rectangle((offset+8,12,offset+71,34),outline=accent)
    font=ImageFont.truetype('art/font.ttf',16)
    word=['NITRO','DRIFT','TYRE','777','DATA','TURBO','M1','RUSH','SPIN','RAM'][index]
    d.text((offset+40,24),word,accent,font=font,anchor='mm')
    for x in range(12+offset,70+offset,8): rect(x,37,x+2,37,white)
atlas(10,164,158,district,'district')

def badges(i):
    c=[gold,'#595578',pink,blue,gold,'#91ff4b',white][i]
    if i<2:
        for radius,col in [(11,ink),(10,c),(7,shade(c,.76))]:
            pts=[]
            for j in range(10):
                a=j*math.pi/5-math.pi/2
                r=radius*(.5 if j%2 else 1)
                pts.append((12+round(math.cos(a)*r),12+round(math.sin(a)*r)))
            d.polygon(pts,col)
        line([5,10,10,10,12,5],white if i==0 else '#8884a3')
        return
    if i==6:
        d.rounded_rectangle((6,2,17,16),5,outline=c,width=3)
        rect(3,10,20,21,ink)
        rect(4,10,19,20,c)
        rect(10,13,13,17,ink)
        return
    poly([0,5,5,0,18,0,23,5,23,18,18,23,5,23,0,18],ink)
    poly([1,6,6,1,17,1,22,6,22,17,17,22,6,22,1,17],c)
    rect(3,6,20,17,shade(c,.26))
    rect(6,3,17,20,shade(c,.26))
    if i==2:
        rect(9,5,14,18,white)
        rect(5,9,18,14,white)
    if i==3:
        poly([12,4,6,13,11,13,8,20,18,9,13,9,16,4],c)
    if i==4:
        for x in (5,10,15):
            rect(x,8,x+3,17,c)
            rect(x+1,6,x+2,7,white)
            rect(x,14,x+3,15,ink)
    if i==5:
        line([6,6,12,12,18,6],c,3)
        line([6,12,12,18,18,12],white,3)
atlas(7,24,24,badges,'badges')

def wings(i):
    kind=i%5
    c=[blue,'#c965ff',gold,'#ff491e','#7bff64'][kind]
    for side in range(2):
        if kind==0:
            poly([0,5,21,14,21,22,4,14,9,14],ink)
            poly([4,8,20,15,20,19,9,15,14,16],c)
            line([2,6,18,13],white)
            line([6,18,17,23],c,2)
        elif kind==1:
            for x,y in [(0,6),(7,13)]:
                poly([x,y,x+7,y+3,x+9,y+14,x+2,y+12],ink)
                line([x+1,y+2,x+4,y+10,x+7,y+11],c,2)
                rect(x+3,y+3,x+6,y+4,white)
        elif kind==2:
            poly([3,13,12,8,19,17,17,34,5,35,2,28],ink)
            poly([4,15,11,10,16,17,15,32,6,33],shade(c,.48))
            line([4,15,11,10,16,17],white,2)
            for y in (20,25,30): line([5,y,14,y-3],c,2)
        elif kind==3:
            for x in (3,8,13):
                y=4+x//2
                rect(x,y,x+5,29,ink)
                rect(x+1,y+1,x+3,26,'#9d80a4')
                rect(x+1,y+1,x+2,21,white)
                line([x+2,y,x+1,y-4,x+3,y-7],c,2)
        else:
            for x,y in [(2,9),(9,3),(7,22)]:
                oval((x,y,x+12,y+12),ink)
                oval((x+2,y+2,x+10,y+10),'#71839f')
                oval((x+3,y+3,x+9,y+9),ink)
                line([x+4,y+6,x+8,y+6],c,2)
        if i>=5:
            line([3,34,14,40,27,40],ink,6)
            line([3,33,14,39,28,39],c,2)
            for x in (10,16,22):
                poly([x,38,x+4,39,x+1,45],white)
        im.paste(im.transpose(Image.Transpose.FLIP_LEFT_RIGHT))
atlas(10,72,48,wings,'rigs')

def hoods(i):
    c=['#42e7ff',pink,gold,'#aa81ff','#f44424'][i]
    poly([1,3,24,3,21,15,5,15],ink)
    poly([3,4,22,4,20,13,6,13],c)
    line([4,5,21,5],white)
    for x in (7,14):
        for y in (7,9,11): line([x,y,x+4,y],ink)
atlas(5,26,18,hoods,'bonnets')

def rival(i):
    car([11,2,6,10][i])
    if i==0:
        rect(11,3,36,9,ink)
        rect(13,4,22,7,pink)
        rect(25,4,34,7,blue)
        rect(17,21,30,25,white)
        line([6,30,15,32,32,32,42,30],'#a2b4db',2)
        for x in (13,32): rect(x,26,x+2,35,ink)
    elif i==1:
        for x in (0,37):
            rect(x,11,x+10,39,ink)
            for n in range(12,37,4):
                line([x,n,x+5,n+2,x+10,n],'#60577b',2)
            rect(x+2,18,x+8,25,'#342553')
            rect(x+3,19,x+7,24,gold)
        line([11,26,15,34,32,34,36,26],'#e44212',3)
    elif i==2:
        rect(6,1,41,25,ink)
        rect(8,3,39,23,'#6d7990')
        rect(10,5,37,14,ink)
        for x in (11,25):
            poly([x,6,x+11,6,x+8,9,x,11],'#5b6598')
            rect(x,12,x+10,13,pink)
        for y in (16,19,22): rect(15,y,32,y+1,ink)
        for x in (5,39):
            rect(x,2,x+3,26,ink)
            rect(x,3,x+1,19,white)
        for x in range(7,38,6): line([x,31,x+4,35],gold,2)
    else:
        for x in (1,38):
            oval((x,11,x+8,30),ink)
            oval((x+1,13,x+7,28),blue)
            oval((x+2,15,x+6,26),'#392e7a')
            line([x+1,21,x+7,21],white,2)
            poly([x,29,x+8,29,x+4,39],blue)
        poly([16,8,24,0,32,8,24,14],ink)
        line([19,7,24,3,29,7],pink,2)
def special(i):
    if i<4:
        rival(i)
        return
    car(2 if i==4 else 14)
    if i==4:
        rect(7,1,40,20,ink)
        for x in range(9,39):
            rect(x,2,x,18,shade('#d4e1ff',.35+.62*math.sin((x-9)*.105)))
        for x in (13,31):
            rect(x,1,x+2,18,ink)
            rect(x+1,2,x+1,17,'#9ab0ef')
        poly([24,2,31,10,24,17,17,10],ink)
        poly([24,4,29,10,24,15,19,10],'#ff4a19')
        line([24,7,22,11,25,12,24,10],gold,2)
        line([7,23,17,25,24,22,31,25,40,23],gold,2)
    else:
        for side in [-1,1]:
            x=24+side*14
            poly([x,18,x+side*9,0,x+side*8,20,x,26],ink)
            line([x,15,x+side*7,4,x+side*6,17],'#46ffad',2)
            line([x,30,x-side*8,28],blue,2)
        oval((13,6,35,25),ink)
        oval((15,8,33,22),'#49ffc3')
        rect(18,13,30,18,ink)
        rect(21,17,26,23,ink)
        rect(23,11,24,22,'#49ffc3')
        for x in (20,24,28): rect(x,21,x+1,24,white)
atlas(6,48,40,special,'rivals')

def landmark(i):
    if i==0:
        # Twin palms and a burnished coastal sunset.
        for y in range(-29,30):
            if y>0 and y%6==0: continue
            w=int(math.sqrt(29**2-y*y))
            rect(47-w,51+y,47+w,51+y,gold if y<0 else '#ff5c56')
        for x,y,direction in [(32,34,1),(74,60,-1)]:
            line([x+direction*11,137,x,y+14,x,y],ink,5)
            for k in range(8):
                a=k*math.pi/4
                for t in range(28):
                    u=x+int(math.sin(a)*t)
                    v=y+int(math.cos(a)*t*.64+.022*t*t)
                    line([u,v,u+2,v+R(2,7)],ink,2)
    elif i==1:
        rect(31,39,69,139,ink)
        poly([27,45,50,4,73,45],'#251838')
        line([30,42,50,5,67,42],gold,2)
        for x in range(35,70,7): rect(x,79,x+2,135,'#876347')
        for y in (35,42,77,111): rect(29,y,71,y+2,'#c69a72')
        oval((34,44,66,76),gold)
        oval((37,47,63,73),'#fae5b6')
        for a in range(12):
            x,y=int(50+12*math.cos(.524*a)),int(60+12*math.sin(.524*a))
            rect(x,y,x+1,y+1,ink)
        line([42,57,50,60,55,51],ink,2)
        line([50,0,50,16],white)
    elif i==2:
        for y in range(9,139):
            w=round(1+(y/24)**2)
            for x in (51-w,51+w): rect(x-1,y,x+1,y,white if y%22<7 else '#fc2947')
            if y%8==0:
                line([51-w,y,51+w,y],pink)
                line([51-w,y,51+w,y+8],'#fb543a')
        for y,w in [(42,12),(79,22)]:
            rect(51-w,y,51+w,y+10,ink)
            rect(51-w,y+2,51+w,y+4,blue)
            rect(51-w,y+7,51+w,y+9,pink)
        rect(50,2,52,11,pink)
    elif i==3:
        for x in (27,69): rect(x,73,x+5,138,ink)
        poly([1,60,50,26,99,60,50,94],ink)
        poly([5,60,50,29,95,60,50,91],gold)
        poly([10,60,50,34,90,60,50,86],'#ca1244')
        d.text((50,61),'777',font=ImageFont.truetype('art/font.ttf',25),fill=white,anchor='mm')
        for x in range(13,90,6):
            for sign in (-1,1):
                y=round(60+sign*(29-.65*abs(50-x)))
                oval((x-1,y-1,x+1,y+1),white)
        for angle in range(8):
            line([50,26,50+16*math.cos(angle*.785),26+16*math.sin(angle*.785)],gold,2)
    else:
        for x in range(12,95,12):
            line([x,139,x,96,50,53],blue,2)
        for w,c in [(47,ink),(43,'#34ffbf'),(40,ink),(33,'#257792'),(30,ink)]:
            poly([50-w,55,50,55-w,50+w,55,50,55+w],c)
        poly([25,45,46,53,44,60,33,56],pink)
        poly([75,45,54,53,56,60,67,56],pink)
        for x in range(42,62,5): rect(x,66,x+2,71,blue)
atlas(5,100,140,landmark,'landmarks')

def portrait(i):
    shade_skin='#b6443a'
    skin='#fa904b'
    sun='#ffd28b'
    if i==0:
        # Tin, quarter turn, visor glint and steel shoulder.
        poly([1,100,5,81,17,71,40,64,43,33,85,53,85,70,117,85,124,103],ink)
        poly([7,100,10,84,26,74,50,66,74,69,105,82,118,102],shade_skin)
        poly([9,97,12,83,26,75,44,73,69,86,74,100],skin)
        poly([29,70,38,65,65,88,89,72,100,80,82,102,47,103],ink)
        line([39,69,59,88,75,89,86,77],'#3f325a',4)
        poly([38,44,36,23,46,10,59,5,78,6,92,17,97,32,94,43,98,51,90,69,79,77,57,72,44,61],ink)
        poly([40,43,39,24,48,13,60,8,76,9,89,18,94,32,90,45,95,51,87,67,79,73,58,69,45,56],shade_skin)
        poly([45,28,53,15,66,9,78,11,90,22,93,32,85,44,94,50,88,63,78,68,63,63,58,47],skin)
        line([49,24,55,16,64,13,75,13],sun,4)
        line([42,29,67,38,94,32],ink,6)
        poly([50,32,73,34,77,45,68,50,55,46,82,36,97,30,94,44,84,46,78,39],ink)
        poly([54,35,72,38,67,46,58,43],pink)
        poly([83,37,93,34,91,41,85,42],pink)
        line([59,41,67,37],white,2)
        line([79,41,84,50,77,51],shade_skin,3)
        poly([65,56,88,53,83,61,72,61],ink)
        line([69,57,85,55],white,2)
        for r,c in [(25,ink),(22,'#545081'),(18,'#a7b8e4'),(13,ink),(10,'#233055'),(6,blue)]:
            oval((100-r,91-r,100+r,91+r),c)
        line([82,84,88,75,98,72],white,3)
        line([39,26,39,20,47,11,59,6],blue,2)
    elif i==1:
        # Michelle, sweeping purple hair and gold racing jacket.
        poly([10,103,14,83,30,70,52,67,85,58,115,79,124,104],ink)
        poly([14,103,18,83,50,69,91,66,117,90,121,103],gold)
        poly([0,63,14,45,7,50,27,18,50,6,86,15,101,41,95,61,126,72,83,84,48,64,24,77],ink)
        poly([4,58,29,30,46,22,70,38,23,67,30,54],'#5921af')
        poly([33,41,39,21,59,12,81,27,83,45,71,68,72,78,50,91,39,76,45,67],ink)
        poly([36,40,41,24,58,16,77,25,82,42,67,65,69,77,52,86,42,76,48,67],shade_skin)
        poly([42,36,48,27,64,24,74,37,64,48,69,52,59,63,50,66,42,59],sun)
        poly([24,35,31,14,51,4,80,7,93,18,108,36,97,35,103,57,119,65,90,63,76,50,72,32,56,26,40,32],ink)
        poly([27,31,36,14,56,6,78,9,95,25,83,20,97,39,95,50,109,61,84,55,75,32,58,23,42,29],'#7722cb')
        line([37,23,48,13,62,10,78,14,88,21],pink,4)
        line([44,15,60,8,73,11],blue,2)
        line([38,37,49,39,72,35,82,30],ink,7)
        for x in [39,55]:
            poly([x,34,x+16,33,x+11,46,x+2,45],ink)
            poly([x+2,36,x+12,35,x+9,42,x+4,42],'#038dce')
            line([x+4,41,x+10,36],blue,2)
        line([46,55,55,56,61,52],pink,3)
        line([46,54,53,54,57,53],white)
        line([78,41,81,52,77,58],gold,2)
        line([31,75,46,96,49,103],white,4)
        line([49,102,72,74,98,69],ink,4)
        for x in range(80,110,9): rect(x,88,x+4,92,ink)
    elif i==2:
        for flip in range(2):
            for x in range(4,50,8):
                line([x,88,x,56,x+20,36],blue,2)
            poly([5,20,30,24,41,13,65,8,65,96,36,84,21,64],ink)
            poly([8,25,32,30,43,15,65,11,65,27,41,30,30,46,17,44],'#66679c')
            poly([18,32,40,34,60,50,60,63,29,54],pink)
            poly([25,38,38,40,54,52,34,49],white)
            line([20,60,35,69,56,71,64,62],'#6897ba',6)
            for x in (39,47,55,63):
                poly([x,72,x+6,72,x+3,88],blue)
            line([30,28,40,13,61,9],white,2)
            im.paste(im.transpose(Image.Transpose.FLIP_LEFT_RIGHT))
        line([64,19,64,39],pink,4)
    else:
        poly([2,96,23,65,68,61,113,96,89,91,77,103,41,103,34,89],pink)
        oval((35,56,91,114),ink)
        oval((39,62,88,108),'#2760d2')
        for r,c in [(36,ink),(33,shade_skin),(29,sun)]:
            oval((63-r,40-r,63+r,40+r),c)
        line([58,16,70,6,59,4,55,9],ink,4)
        rect(28,28,99,45,ink)
        for x in (47,79):
            oval((x-15,23,x+15,51),ink)
            oval((x-11,26,x+11,47),'#1781c5')
            line([x-7,39,x+2,29],blue,4)
            rect(x+3,31,x+6,34,white)
        poly([51,56,75,56,68,65,59,65],ink)
        rect(60,61,68,64,pink)
        rect(61,56,65,59,white)
        poly([64,75,68,84,80,84,71,91,74,101,64,94,54,101,57,91,48,84,60,84],gold)
atlas(4,128,104,portrait,'cast')

# Animated shoulder signs, broken beacon, and splintered safety glass.
def marquee(i):
    if i==6:
        poly([6,15,13,11,20,16,31,8,28,16,34,17,32,22,6,22],ink)
        line([8,15,13,14,15,18,24,17,30,11],white)
        line([9,20,31,19],'#7d678f',2)
        return
    c=[gold,blue,pink][i//2]
    poly([0,4,5,0,37,0,39,3,36,20,32,23,1,23],ink)
    line([2,5,6,2,36,2,34,19,31,21,3,21,2,5],'#7774a3',2)
    rect(4,5,33,18,'#351b42')
    for j in range(3):
        x=6+9*j
        line([x,6,x+6,11,x,17],c if (i+j)%2 else shade(c,.46),3)
        line([x+1,6,x+5,10],white if (i+j)%2 else c)
    for x in (4,32):
        rect(x,3,x+2,3,white)
        rect(x,20,x+1,20,c)
atlas(7,40,24,marquee,'marquee')

def fragments(i):
    for j in range(4):
        x,y = 2+(j*7+i)%10, 2+(j*5+i*3)%10
        poly([x-2,y-2,x+4,y,x,y+4],['#3895c6',blue,white,'#76bcff'][j])
        line([x-2,y-2,x+3,y],white)
atlas(4,16,16,fragments,'glass')

def flame(i):
    for k,c in enumerate([ink,'#ad2049','#fb391d','#ff9a17',gold,white]):
        x=12+int(math.sin(i*1.57+k*.3)*3)
        y=3+k*4
        r=10-k
        poly([12-r,27,12-r,12+k*2,8,17+k,x,y,15,16+k,21,9+k*3,12+r,25,16,30,7,30],c)
    for j in range(3):
        x,y=(i*7+3+j*4)%22,(i*7+j*5)%11
        line([x,y,x+1,y+2],gold)
atlas(4,24,32,flame,'fire')

# Four hand-drawn gesture frames for each delivery.
def action(i):
    frame,k=divmod(i,8)
    baby(k)
    if frame==0: return
    if k==0:
        line([11,10,14,9-frame],ink,4)
        oval((12,6-frame,15,9-frame),'#ffce8e')
        rect(8,7,11,8,white)
    elif k==1:
        rect(1,5,4,5,white if frame==2 else ink)
        rect(8,7,11,8,pink)
        if frame==2: line([3,9,1,12],gold,2)
    elif k==2:
        rect(4,5,13,5,white if frame==2 else blue)
        line([7,7,9,8,11,7],ink)
        rect(5,10,12,11,gold)
        rect(6,11,10+frame,12,white)
    elif k==3:
        for x in (1,13):
            oval((x-1,7-frame,x+2,10-frame),'#afff42')
            rect(x,8-frame,x+1,8-frame,white)
    elif k==4:
        for y in [2,6,9]: line([frame-1,y,5,y],white)
        rect(6,4,12,4,blue)
        line([1,13,7,11],pink,2)
    elif k==5:
        oval((8-frame//2,6,10+frame,9+frame),ink)
        rect(9,8+frame,10,8+frame,pink)
        line([5,6,4,8+frame],blue,2)
    elif k==6:
        line([5,4,8,5,6,6],white)
        line([13,4,10,5,12,6],white)
        oval((7,7,10+frame,9),white)
    else:
        rect(4,4,13,6,'#17442e')
        rect(4+frame*2,4,6+frame*2,6,'#adff24')
        rect(7,10,9,12,white if frame%2 else blue)
atlas(32,16,16,action,'actions')

def fireworks(i):
    for j in range(20):
        a=j*math.pi/10
        r=4+i*(2.7+j%2*.81)
        for k in range(4):
            x=32+round((r-k)*math.cos(a))
            y=29+round((r-k)*math.sin(a)+i*i*.14)
            rect(x,y,x+int(k==0),y+int(k==0),[white,gold,pink,'#aa286a'][k])
atlas(8,64,64,fireworks,'salute')

def reaction_face(i):
    portrait(1 if i==0 else 3)
    if i==0:
        poly([44,55,50,50,60,51,63,58,55,62,48,61],ink)
        line([48,54,53,52,59,53],white,2)
        line([50,59,55,58,58,58],pink,2)
        line([38,31,51,36,68,29],ink,4)
        line([37,33,50,38,69,31],pink,2)
        line([90,9,93,19,102,16],gold,4)
        line([96,28,97,21,105,20],gold,3)
    else:
        for x in [47,79]:
            poly([x,26,x+3,33,x+11,35,x+4,38,x+6,45,x,40,
                  x-7,45,x-4,38,x-10,35,x-3,33],gold)
        rect(55,56,71,58,white)
atlas(2,128,104,reaction_face,'reactions')

# Side elevations for the trophy garage and overhead traffic.
def coupe(i):
    paint='#'+('0bebde ef32af e95b15 a144ff c1ef23 688199 ffad12 e92442 b4d9ff 2769ff 92cfff 47286f 89899f 403953 d0357a'.split()[i])
    mid=shade(paint,.63)
    hi=shade(paint,1.55)
    trim=[gold,blue,pink,white][i%4]
    heavy=i in (2,6,7,12,13,14)
    h=6 if i==6 else 9 if heavy else 13
    rear=19 if i==6 else 30 if heavy else 42
    nose=66+(i%3)*4
    if not heavy:
        line([18,29,12,11,4,11,29,11],ink,5)
        line([5,10,28,10],paint,3)
        line([6,9,23,9],hi)
        line([11,12,17,24],mid,2)
    poly([3,27,8,22,23,21,rear,h, nose,h,nose+22,23,112,26,123,32,126,46,7,46,2,39],ink)
    poly([6,28,11,24,24,23,rear+1,h+2,nose,h+2,nose+21,25,112,28,121,33,123,44,8,44],mid)
    poly([9,26,30,24,91,25,112,28,121,33,119,36,7,37],paint)
    poly([27,24,rear+3,h+3,nose-1,h+3,nose+17,24],ink)
    poly([32,22,rear+4,h+4,nose-2,h+4,nose+13,22],'#33417b')
    line([rear+6,h+4,nose-4,h+4,nose+6,19],'#77befb')
    line([rear+11,h+3,rear+10,23],ink,3)
    line([rear+4,h+1,nose-3,h+1],hi)
    line([8,26,23,24,78,25,110,28],hi,2)
    line([11,41,88,41,119,38],ink,3)
    line([32,44,93,44],trim)
    line([6,29,15,29],pink,3)
    line([109,30,120,32],white,3)
    rect(115,37,124,40,ink)
    if i%3==0:
        poly([38,29,65,28,53,33,87,29,51,40,58,34,38,36],trim)
    elif i%3==1:
        for x in range(39,76,9):
            poly([x+5,28,x+10,28,x+3,38,x-2,38],trim)
    else:
        line([37,30,48,34,59,28,72,36,88,29],trim,3)
    rect(51,26,56,27,ink)
    if heavy and i!=6:
        rect(87,16,108,25,ink)
        rect(88,17,106,20,white)
        for x in range(90,108,4): rect(x,21,x+1,24,'#9196b8')
    if i>=10:
        for x in [8,13,18]:
            line([x,22,x-6,10],ink,4)
            line([x,21,x-6,9],white,2)
    for x in (24,99):
        for r,c in [(13 if heavy else 12,ink),(10,'#373350'),(9,ink),(7,'#b5bee0'),(6,'#48405e')]:
            oval((x-r,42-r,x+r,42+r),c)
        for k in range(6):
            line([x,42,x+round(6*math.cos(k*1.047)),42+round(6*math.sin(k*1.047))],white,2)
        oval((x-2,40,x+2,44),trim)
atlas(15,128,56,coupe,'collection')

def chopper(i):
    line([5,11,26,14,34,9],ink,4)
    line([5,10,26,13],pink,2)
    poly([1,6,6,6,9,12,6,15],ink)
    oval((21,7,42,19),ink)
    line([23,11,28,8,35,8,40,13],white,2)
    poly([33,9,37,10,40,14,33,14],blue)
    line([24,15,32,16,38,16],pink,2)
    line([31,7,31,4],ink,3)
    line([8+i*6,4,53-i*6,4],white)
    line([24,18,26,21,40,21],ink,2)
    rect(4,7,5,8,gold if i%2 else pink)
atlas(4,56,24,chopper,'chopper')

def glow(_):
    for r in range(47,0,-1):
        oval((48-r,48-r,48+r,48+r),(255,255,255,int(185*(1-r/48)**2)))
atlas(1,96,96,glow,'light')


# Custom trim aligns to each of the eight hero poses.
def trim(i):
    style,pose=divmod(i,8)
    bob=[0,-1,-2,0,-2,-3,-1,1][pose]
    y=33+bob
    if style in (0,1):
        if style==0:
            poly([30,y-7,26,y-16,34,y-13,36,y-20,41,y-14,47,y-18,44,y-6,37,y-4],ink)
            line([31,y-12,35,y-9,37,y-16,40,y-10,44,y-13],pink,3)
            line([36,y-12,38,y-8,41,y-9],gold,2)
        else:
            poly([28,y-4,31,y-12,43,y-12,46,y-7,54,y-5,46,y-3],ink)
            rect(32,y-10,43,y-6,blue)
            line([31,y-5,51,y-5],white)
            rect(39,y-10,41,y-8,pink)
    elif style in (2,3):
        rect(30,y-1,47,y+3,ink)
        for x in [32,40]:
            line([x,y,x+5,y,x+3,y+2,x+1,y+2],gold if style==2 else blue,2)
            rect(x+1,y,x+2,y,white)
    else:
        c=gold if style==4 else '#31fcbe'
        hand=[(57,65),(56,64),(63,60),(57,65),(49,61),(61,22),(70,34),(69,53)][pose]
        for x,v,r in [(54,44+bob,9),(*hand,6)]:
            oval((x-r,v-r,x+r,v+r),ink)
            oval((x-r+2,v-r+2,x+r-2,v+r-2),c)
            rect(x-r+1,v-2,x+r-1,v+2,ink)
            line([x-2,v,x+2,v],white)
            line([x-r+2,v-3,x-1,v-r+2],white)
atlas(48,80,86,trim,'trim')
