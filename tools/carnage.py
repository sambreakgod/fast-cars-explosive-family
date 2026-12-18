"""Draw four front-facing boss rigs and a mirrored flyover kit at native resolution."""
from PIL import Image, ImageDraw

ink, shade, steel, silver, ice, red, gold, white = (
    '#0c0824','#312450','#66649a','#b6c6ed','#45f9ff','#ff2559','#ffcb35','#fff5ea')
rigs = Image.new('RGBA',(256,56))
for i,(base,mid,gloss) in enumerate([
        ('#79132e','#db2735','#ff7b34'),('#284731','#66a92a','#d1ff59'),
        ('#291338','#662b88','#dca5ff'),('#8e4938','#ed9c77','#ffe3bd')]):
    image=Image.new('RGBA',(64,56))
    d=ImageDraw.Draw(image)
    def r(x,y,a,b,c):
        d.rectangle((x,y,a,b),fill=c)
    def poly(pts,c):
        d.polygon(pts,c)
    def pair(x,y,w,h,c):
        for a in (x,64-x-w): r(a,y,a+w-1,y+h-1,c)
    def rims(x,y):
        pair(x,y,10,17,ink)
        for t in range(4):
            pair(x+1,y+t*4+1,3,2,shade)
            pair(x+6,y+t*4+2,3,2,shade)
    rims(10,37)
    if i==0: # articulated cab with corrugated container and dual diesel stacks
        r(10,1,53,25,ink); r(11,2,52,23,steel)
        for x in range(12,53,4): r(x,3,x+1,17,silver)
        pair(6,4,5,29,ink); pair(7,6,2,22,white); pair(5,5,7,2,steel)
        for y in range(9,24,4): pair(7,y,3,1,shade)
        pair(1,17,11,3,ink); pair(1,14,5,11,shade); pair(2,15,2,7,silver)
        rims(4,35)
    elif i==1: # scrapyard dinosaur, piston fists and steel horns
        for x,y in [(5,5),(12,0),(21,1),(28,0)]:
            pts=[(x,y),(x+9,y+4),(x+10,24),(x+3,15)]
            for s in [pts,[(63-a,b) for a,b in pts]]:
                poly(s,ink); poly([(a,b+2) for a,b in s[:3]],mid)
        pair(1,17,15,26,ink); pair(2,18,10,10,base); pair(3,19,8,4,gloss)
        for y in [26,31,36]:
            pair(0,y,12,4,shade); pair(1,y,9,2,silver); pair(1,y,3,2,white)
        rims(3,39)
    elif i==2: # gothic coach with violet lanterns
        poly([(9,24),(11,7),(19,4),(32,1),(44,4),(52,7),(55,24)],ink)
        for y in [6,9]: pair(11,y,15,1,gloss)
        r(31,0,32,12,gold); r(28,4,35,5,gold)
        for y,w,c in [(6,1,gold),(10,5,steel),(14,8,ink),(16,6,mid),(17,3,white),(23,8,gold)]:
            pair(7-w//2,y,w,7,c)
        pair(6,26,3,15,gold)
    else: # cream camper, panoramic window, striped awning and rooftop luggage
        r(16,1,47,12,ink); r(18,2,32,9,red); r(34,4,45,9,ice)
        pair(21,2,2,7,shade)
        r(6,7,57,37,ink); r(7,8,56,32,gloss); r(8,10,55,23,shade)
        for x in range(9,53,6): r(x,11,x+2,22,steel)
        for x in range(6,57,4): r(x,8,x+3,12,red if x%8==6 else white)
        pair(4,23,9,6,ink); pair(5,24,7,3,ice)
    y=[10,9,12,18][i]
    poly([(7,43),(10,y+6),(15,y),(48,y),(53,y+6),(56,43)],ink)
    r(12,y+4,51,39,base); r(15,y+1,48,y+4,mid); r(16,y+1,47,y+1,gloss)
    if i==0:
        for x in range(17,48,6): r(x,12,x+2,13,gold)
    r(14,y+5,49,31,ink); r(16,y+6,47,29,shade)
    for x in [19,23,37]:
        for j in range(3): r(x-j,y+6+j,x+4-j,y+6+j,steel)
    pair(14,y+5,1,11,silver); r(31,y+5,32,30,ink)
    for j in range(4):
        pair(15+j*3,25+j,4,3,red); pair(16+j*3,26+j,2,1,white)
    r(10,31,53,45,mid); r(10,31,53,32,gloss)
    pair(6,34,15,14,ink); pair(7,35,13,11,base); pair(8,35,12,2,gloss)
    pair(8,39,11,5,ink); pair(9,40,9,3,ice if i!=2 else gold); pair(10,40,7,2,white)
    r(20,33,43,48,ink)
    if i==1:
        for x in range(21,43,4):
            poly([(x,34),(x+3,34),(x+1,41)],white)
            poly([(x,46),(x+3,46),(x+1,42)],gold)
    else:
        for j in range(21,43,3): r(j,34,j,45,silver)
        r(21,36,42,37,steel)
    r(7,46,56,50,ink); r(8,47,55,48,silver); pair(9,47,9,1,white)
    pair(17,44,3,8,shade); pair(18,44,1,6,steel)
    r(27,46,36,50,ink); r(28,47,35,49,gold); r(13,52,50,52,mid)
    rigs.paste(image,(64*i,0))
rigs.save('art/carnage.png')

bridge=Image.new('RGBA',(112,36))
d=ImageDraw.Draw(bridge)
r(0,2,110,25,ink)
for y,c in [(3,silver),(5,steel),(16,steel),(18,silver),(23,shade),(25,ice)]:
    r(0,y,109,y,c)
for x in range(0,108,12):
    r(x,6,x+2,15,steel)
    for n in range(9): r(x+n,14-n,x+n+2,15-n,shade)
    r(x,19,x+2,20,white)
for x in [5,52,100]:
    r(x,0,x+5,3,ink); r(x+1,0,x+4,1,gold)
for x in [4,78]:
    r(x,26,x+15,35,ink); r(x+2,27,x+12,35,shade); r(x+2,28,x+4,35,steel)
r(42,4,70,23,ink); r(43,5,69,22,red); r(44,6,68,21,shade)
for i in range(3):
    for y in range(9):
        x=47+6*i+4-abs(y-4)
        r(x,9+y,x+2,9+y,gold)
bridge.save('art/flyover.png')
