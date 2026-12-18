"""Full Throttle sprite sheets. Reuse the in-house animation poses."""
from PIL import Image, ImageDraw

ink, snow, mint, amber, red = '#100e28','#fff4df','#59fcdf','#ffcf32','#ff375c'
steel, mid, shade = '#ccdafa','#798abb','#403862'
sheet = Image.new('RGBA',(64,128))
lab = Image.open('art/lab.png')
for row in range(8):
    for i in range(4):
        tile = lab.crop((16*i,16*row,16*i+16,16*row+16))
        d = ImageDraw.Draw(tile)
        light = amber if row>=4 else mint
        if i==0: # shark helmet and tracked chassis
            d.polygon([(4,4),(5,1),(8,2),(9,0),(12,3),(14,4)],steel,ink)
            d.rectangle((4,4,13,4),mid)
            for x in [5,8,11]: d.line((x,4,x+1,5),snow)
            d.rectangle((0,10,15,15),ink)
            d.rectangle((1,10,12,11),light)
            d.line((10,10,15,8),steel,2)
            for x in range(2,14,4): d.rectangle((x+row%2,13,x+1+row%2,14),mid)
        elif i==1: # getaway driver
            d.rectangle((3,1,13,4),ink)
            d.line((6,2,11,2),red)
            d.ellipse((5,9,13,15),shade,ink)
            d.line((6,11,12,11),snow)
            d.line((9+row%3,11,9,14),light)
        elif i==2: # silver bun, cat-eye glasses
            d.ellipse((1,0,7,5),steel,ink)
            d.rectangle((5,1,12,3),steel)
            for x in [4,10]:
                d.rectangle((x,4,x+4,7),red)
                d.rectangle((x+1,5,x+3,6),ink)
                d.point((x+2,5),snow)
            d.rectangle((8,8,10,8+row%2),red)
            for x in [6,9,12]: d.point((x,11),snow)
        else:
            d.rectangle((4,1,13,4),ink)
            d.rectangle((2,4,15,4),light)
            d.ellipse((0,8,7,15),amber,ink)
            d.line((3,10,3,13),ink)
            d.rectangle((10,10,15,14),shade,ink)
            d.line((12,11,13,11),amber)
        sheet.paste(tile,(16*i,16*row))
sheet.save('art/boost.png')

# Twin induction pipes, belts, alloy heads and an orange fan.
motor = Image.new('RGBA',(24,20))
d = ImageDraw.Draw(motor)
d.rectangle((3,6,20,17),ink)
for x in range(5,20,4):
    d.line([(x,9),(x,15),(x-2,18)],mid,3)
    d.line([(x-1,8),(x-1,15)],steel)
for x in [1,14]:
    d.rectangle((x,3,x+8,11),ink)
    d.rectangle((x+1,4,x+7,8),mid)
    for j in [4,6,8]: d.line((x+1,j,x+6,j),steel)
for x in [7,13]:
    d.rectangle((x,0,x+5,5),ink)
    d.rectangle((x+1,1,x+4,4),snow)
    d.rectangle((x+2,2,x+4,3),shade)
d.ellipse((7,7,16,16),ink,steel)
for a,b in [((9,9),(14,14)),((9,14),(14,9))]: d.line((a,b),red,2)
d.rectangle((11,11,12,12),amber)
motor.save('art/v8.png')

heroes = Image.open('art/heroes.png').convert('RGBA')
crew = Image.new('RGBA',(640,172))
for team in range(2):
    for pose in range(8):
        x = pose*80
        tile = heroes.crop((x,0,x+80,86))
        d = ImageDraw.Draw(tile)
        glow = [mint,amber][team]
        # Pit robots and the devil twins.
        for cx,cy,r in [(20,13,8),(38,34 if pose not in [2,4] else 33,10)]:
            if team:
                for side in [-1,1]:
                    d.polygon([(cx+side*3,cy-6),(cx+side*r,cy-15),(cx+side*r,cy-2)],red,ink)
            d.rounded_rectangle((cx-r,cy-r+1,cx+r,cy+r),5,[shade,'#a22450'][team],ink,2)
            d.rectangle((cx-r+1,cy-3,cx+r,cy+2),ink)
            d.rectangle((cx-r+3,cy-2,cx+r-1,cy),glow)
            d.line((cx-3+pose%5,cy-2,cx-4+pose%5,cy),snow)
            for j in [-2,1,4]: d.line((cx+j,cy+4,cx+j,cy+6),steel)
        crew.paste(tile,(x,86*team))
crew.save('art/crew.png')

# Two additional speaking frames, aligned to the original title cast.
cast = Image.open('art/cast.png').convert('RGBA')
mouths = Image.new('RGBA',(512,208))
for row in range(2):
    tile = cast.copy()
    d = ImageDraw.Draw(tile)
    for x,y,r in [(76,56,10),(181,55,7),(447,56,10)]:
        depth = 4+row*3
        d.polygon([(x-r,y),(x+r,y-1),(x+r-3,y+depth),(x-r+4,y+depth)],ink)
        d.line((x-r+2,y,x+r-2,y-1),snow)
        d.line((x-2,y+depth-1,x+4,y+depth-1),red,2)
    for i in range(9):
        x = 296+6*i
        depth = 3+((i+row*2)*7)%12
        d.rectangle((x,73,x+2,73+depth),mint)
    mouths.paste(tile,(0,row*104))
mouths.save('art/talk.png')
