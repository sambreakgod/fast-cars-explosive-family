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
        for x in range(18,31,4): poly([x,31,x+2,31,x+1,33],white)
atlas(16,48,40,car,'cars')
def hero(frame):
    # Eight poses per costume: breathing, stepping, release, follow-through.
    outfit, pose = divmod(frame, 8)
    suit=[gold,blue,pink,'#ff5216','#9fff37'][outfit]
    steel=['#96abd7','#5cf4ff','#faa4ff','#ff8834','#70fb99'][outfit]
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
atlas(40,80,86,hero,'heroes')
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
