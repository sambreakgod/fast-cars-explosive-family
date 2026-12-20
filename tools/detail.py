"""Hand-placed 1x overlay frames aligned with the original 80x86 and 48x40 poses."""
from PIL import Image, ImageDraw
ink, deep, chrome, white, aqua, gold = '#10092a','#474267','#aaaacd','#fff9df','#40ffff','#ffb236'
sheet = Image.new('RGBA',(320,86))
for f in range(4):
    tile = Image.new('RGBA',(80,86))
    d = ImageDraw.Draw(tile)
    # Machined shoulder rings, light bar, seams and brass belt buckle.
    d.arc((45,36,63,52),192,327,chrome)
    d.arc((46,37,62,51),220,305,white)
    for x,y in [(46,42),(60,42),(48,48),(58,48)]:
        d.point((x,y),deep)
        d.point((x,y-1),white)
    for j in range(4):
        d.line((50+j*2,43,50+j*2,44),white if j==f else aqua)
    d.line([(31,61),(32,60),(39,60),(40,61)],gold)
    d.line([(34,61),(36,61),(34,63),(37,63)],white)
    for x,y in [(21,69),(47,69)]:
        d.line([(x,y),(x+6,y),(x+4,y+3),(x,y+3)],deep)
        d.point((x+1,y+1),chrome)
    # Hair moving in the slipstream, moving visor reflection.
    d.line([(12,18),(8,22+f%2),(4,23+f)],'#8734be')
    d.line([(14,21),(9,26),(6,28-f)],'#ee3def')
    d.line((32+f*2,35,33+f*2,33),white)
    sheet.paste(tile,(80*f,0))
sheet.save('art/harness.png')
sheet = Image.new('RGBA',(192,40))
for f in range(4):
    tile = Image.new('RGBA',(48,40))
    d = ImageDraw.Draw(tile)
    # Intake mesh, hood latches, bumper corners and windshield sweep.
    for x in [10,34]:
        d.line((x,30,x+3,30),chrome)
        d.point((x+2,31),white)
    for x in range(18,31,2):
        d.point((x,32),deep)
        d.point((x-1,33),chrome)
    for x in [15,32]:
        d.line((x,22,x+1,22),ink)
        d.point((x,21),white)
    x=16+f*5
    d.line((x,16,x+3,12),'#829ada')
    d.line((x+2,16,x+5,12),deep)
    sheet.paste(tile,(48*f,0))
sheet.save('art/intake.png')
