extends "res://scripts/freeway.gd"

const SALUTE = preload("res://art/salute.png")
const DISTRICT = preload("res://art/district.png")
const SCRAP = preload("res://art/scrap.png")
const TITLE = preload("res://art/title.png")
const LOGO = preload("res://art/logo.png")
const CITY = preload("res://art/cities.png")
const ROAD = preload("res://art/road.png")
const CARS = preload("res://art/cars.png")
const BABIES = preload("res://art/babies.png")
const PAINTS = preload("res://art/paints.png")
const PAINT_NAMES = ["Garage","Mint","Ember","Pit Bots","Pit Devils"]
const HERO = preload("res://art/heroes.png")
const BLAST = preload("res://art/blast.png")
const FONT = preload("res://art/font.ttf")
const INK = Color("0c0824")
const PINK = Color("ff327b")
const ICE = Color("4efff9")
const YELLOW = Color("ffdb36")
const WHITE = Color("fff7ee")
const GREY = Color("918db7")
var buttons = []
var cursor = 0
var garage_from = "menu"
var hover = Vector2(-1,-1)
var previous = ""

func hero_sheet():
	if p.paint>=3: return preload("res://art/crew.png")
	return PAINTS if p.paint else HERO

func hero_index():
	if p.paint>=3: return (p.paint-3)*8
	return (p.paint-1 if p.paint else p.outfit)*8

func box(x,y,w,h,col):
	draw_rect(Rect2(x,y,w,h),col)

func label(msg,x,y,size=12,col=WHITE,center=false):
	var pos = Vector2(x,y)
	if center: pos.x-=round(FONT.get_string_size(msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x*.5)
	draw_string(FONT,pos+Vector2(1,2),msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size,INK)
	draw_string(FONT,pos,msg,HORIZONTAL_ALIGNMENT_LEFT,-1,size,col)

func sprite(tex,i,w,h,pos,scale_factor=1.0,tint=Color.WHITE):
	var dimensions = Vector2(w,h)*scale_factor
	var columns = maxi(1,int(tex.get_width()/w))
	draw_texture_rect_region(tex,Rect2((pos-dimensions*.5).round(),dimensions.round()),Rect2((i%columns)*w,(i/columns)*h,w,h),tint)

func button(id,msg,x,y,w=220,h=29):
	var rect = Rect2(x,y,w,h)
	var active = buttons.size()==cursor
	buttons.append([rect,id])
	var fill = YELLOW if active else Color("171039ef")
	var slant = 7
	draw_colored_polygon([Vector2(x+slant,y),Vector2(x+w,y),Vector2(x+w-slant,y+h),Vector2(x,y+h)],fill)
	box(x+2,y+h-2,w-slant,2,PINK if active else Color("503782"))
	if active:
		if not p.lite:
			var shine = fmod(clock*115,w-20)
			box(x+8+shine,y+1,12,2,WHITE)
		for i in 2:
			draw_polyline([Vector2(x+12+6*i,y+h/2-4),Vector2(x+16+6*i,y+h/2),Vector2(x+12+6*i,y+h/2+4)],INK,2)
		draw_string(FONT,Vector2(x+round((w-FONT.get_string_size(msg,0,-1,14).x)*.5),y+h/2+5),msg,0,-1,14,INK)
	else:
		label(msg,x+w/2,y+h/2+5,14,WHITE,true)

func heading(title):
	box(0,0,640,360,Color("08051bf6"))
	label("BREAKGOD   //   FAMILY ARCADE",320,23,10,ICE,true)
	label(title,320,52,24,YELLOW,true)
	box(112,63,416,2,PINK)

const BADGES = preload("res://art/badges.png")
const RIGS = preload("res://art/rigs.png")
const BONNET = preload("res://art/bonnets.png")
const CITY_CODES = ["LA","LDN","TYO","LV","NET"]
const TAGLINES = ["Blink and he shifts","Never races alone","Built like a car park","A family of exhausts","The end of the road"]
var district = 0
var garage_note = ""
var note_timer = 0.0

func stars(pos,count,zoom=1.0):
	for i in 3:
		sprite(BADGES,0 if i<count else 1,24,24,pos+Vector2((i-1)*25*zoom,0),zoom)

func city_map():
	box(0,0,640,360,INK)
	draw_texture_rect_region(CITY,Rect2(0,0,640,148),Rect2(680*district+20,0,640,148))
	box(0,0,640,148,Color("0b06266b"))
	box(0,0,640,31,INK)
	label("Story   /   City map",17,21,16,YELLOW)
	var total = 0
	for n in p.stars: total+=n
	sprite(BADGES,0,24,24,Vector2(512,15),.75)
	label("%03d / 150"%total,530,20,12,WHITE)
	var route = PackedVector2Array()
	for i in 5:
		route.append(Vector2(72+i*124,[94,66,101,69,91][i]))
	draw_polyline(route,INK,11)
	for i in range(1,5):
		var col = ICE if p.best>10*i else GREY
		draw_line(route[i-1],route[i],col,4)
		var mid = route[i-1].lerp(route[i],fmod(clock*.65,1))
		if p.best>10*i: box(mid.x-3,mid.y-3,6,6,WHITE)
	for i in 5:
		var pos = route[i]
		var active = district==i
		var locked = i*10>=p.best
		buttons.append([Rect2(pos-Vector2(46,24),Vector2(92,48)),"city"+str(i)])
		var tint = YELLOW if active else GREY if locked else ICE
		box(pos.x-40,pos.y-17,80,34,tint)
		box(pos.x-38,pos.y-15,76,30,INK)
		if cursor==i: box(pos.x-35,pos.y+20,70,3,PINK)
		if locked: sprite(BADGES,6,24,24,pos-Vector2(24,0),.56)
		label(CITY_CODES[i],pos.x+(9 if locked else 0),pos.y+5,15,tint,true)
	box(0,146,640,2,PINK)
	label(AREAS[district],24,175,17,YELLOW)
	var base = 10*district
	var earned = 0
	for i in 10: earned+=p.stars[base+i]
	label("%d / 30 stars"%earned,484,174,12,ICE)
	for i in 10:
		var n = base+i+1
		var x = 21+60*i
		var locked = n>p.best
		var boss = n%5==0
		buttons.append([Rect2(x,189,56,60),"wave"+str(n)])
		var sel = cursor==5+i
		box(x,189,56,60,Color("392351") if not locked else Color("201931"))
		box(x,189,56,3,YELLOW if sel else PINK if boss else GREY if locked else ICE)
		if locked: sprite(BADGES,6,24,24,Vector2(x+28,213),.8, GREY)
		else: label("%02d"%n,x+28,220,18,YELLOW if sel or n==p.wave else WHITE,true)
		stars(Vector2(x+28,237),p.stars[n-1],.59)
		if sel: box(x,249,56,3,YELLOW)
	if p.best<=base:
		label("Clear wave %02d to unlock this city"%base,320,281,13,PINK,true)
	else:
		label("Select a wave   /   Pink marks boss fights",320,277,12,ICE,true)
		label("Earn stars for clearing, protecting civilians and stopping every car",320,295,9,WHITE,true)
	button("story","Continue  %02d"%p.wave,112,309,231,34)
	button("menu","Back",355,309,172,34)

func garage():
	box(0,0,640,360,INK)
	draw_texture_rect_region(CITY,Rect2(0,0,640,170),Rect2(680*area+20,0,640,170))
	box(0,0,640,170,Color("0c082486"))
	box(0,0,640,40,INK)
	label("Garage",15,27,17,YELLOW)
	label("$%d"%p.coins,504,27,15,ICE)
	for i in 7:
		var tier = p.up[i]
		var y = 51+i*35
		var sel = cursor==i
		buttons.append([Rect2(232,y,386,32),"up"+str(i)])
		box(232,y,386,32,Color("4b2250") if sel else Color("181036"))
		box(232,y,4,32,YELLOW if sel else PINK)
		label(UP[i],246,y+21,13,YELLOW if sel else WHITE)
		for j in 5:
			box(416+j*21,y+11,17,11,ICE if tier>j else Color("443759"))
			if sel and j==tier: box(416+j*21,y+21,17,2,YELLOW)
		label("MAX" if tier==5 else "$%d"%price(i),571,y+21,13,ICE if tier==5 or price(i)<=p.coins else GREY,true)
	for i in 7:
		box(24+i*8,234-i*3,185-16*i,2,Color("693254") if i%2 else Color("c34179"))
	for i in 12:
		var beam = fposmod(i*23+clock*61,210)
		box(14+beam,239,9,2,ICE if i%2 else PINK)
	var index = clampi(cursor,0,6)
	var phase = fmod(clock*(1+p.up[index]*.14),1.5)/1.5
	sprite(hero_sheet(),hero_index()+(5+int(phase*3) if index<4 else int(clock*3)%2),80,86,Vector2(117,144),2.0)
	if index<4:
		var at = Vector2(150+phase*48,196-sin(phase*PI)*82)
		var slot = 1+int(clock/1.5)%6
		var id = loadout(slot)
		var frame = int(clock*7)%4
		if id>=15:
			sprite(preload("res://art/boost.png"),id-15+4*(frame+(4 if p.midnight & (1<<(slot-1)) else 0)),16,16,at,1.4)
		elif id>=9:
			var costume = 4 if p.midnight & (1<<(slot-1)) else 0
			sprite(preload("res://art/lab.png"),slot-1+6*(frame+costume),16,16,at,1.4)
		else:
			sprite(preload("res://art/actions.png"),slot+8*frame,16,16,at,1.4)
		label(Powers.NAMES[id-9] if id>=9 else AMMO[slot],113,57,10,ICE,true)
		if phase>.74: sprite(BLAST,int((phase-.74)*28),64,64,at,.6+.11*p.up[2])
	else:
		for n in 5: box(38+34*n,221,30,5,ICE if n<p.up[index] else GREY)
	button("outfit",PAINT_NAMES[p.paint] if p.paint else profile.SUITS[p.outfit],24,247,184,34)
	var count = profile.suit_count()
	label("Suit %d / %d"%[p.outfit+1,count],116,299,11,ICE,true)
	label("Next at wave %d"%profile.GATES[count] if count<5 else "Secret / 100 stars" if count==5 else "Collect 5 bosses" if count==6 else "All suits unlocked",116,319,11,YELLOW,true)
	var hints = ["Throw damage","Shots per sec","Blast size","Flight speed","Ammo slots","Charge rate","Defence"][index]
	label(garage_note if clock<note_timer else hints+"   %d / 5"%p.up[index],235,322,10,ICE)
	button("collection","Collection",302,4,183,34)
	if garage_from=="menu": button("showroom","Showroom",119,4,176,34)
	button("wardrobe","Style",23,325,184,31)
	button(garage_from,"Back",481,302,137,34)

func results():
	box(0,0,640,360,INK)
	draw_texture_rect_region(PANORAMA if mode==TOUR else CITY,Rect2(0,0,640,150),Rect2((tour_city() if mode==TOUR else area)*680+20,0,640,150))
	box(0,0,640,150,Color("13062496"))
	if screen=="win" or victory:
		for side in [-1,1]:
			sprite(hero_sheet(),hero_index()+5+int(clock*5)%3,80,86,Vector2(320+side*262,184+sin(clock*6)*5),1.28)
	if not p.lite:
		for side in [-1,1]:
			var t = fposmod(page_age+side*.21,1.2)
			if t<.85:
				sprite(SALUTE,int(t*9),64,64,Vector2(320+side*210,78),1.8)
	for i in 48:
		var x = fmod(147*i+clock*23,640)
		var y = fmod(i*87+page_age*(35+i),298)
		box(x,y,2,4,[PINK,ICE,YELLOW][i%3])
	var title = "Wave %02d clear!"%wave
	if screen=="win": title = "Humanity wins!"
	elif mode==REMATCH: title = "Rematch won!"
	elif mode==ARENA: title = "Titan down!"
	elif mode==DAILY: title = "Daily / "+MEDALS[rating]
	elif mode==SECRET: title = "Phantom down!"
	elif mode==WEEKLY: title = "Weekly won!" if victory else "Goal missed"
	elif mode==RUSH: title = "Rush champion!" if victory else "Boss %d down!"%(area+1)
	label(title,320,40,26,YELLOW,true)
	for i in 3:
		var t = clampf((page_age-i*.16)*5,0,1)
		sprite(BADGES,0 if i<rating else 1,24,24,Vector2(260+60*i,82-20*(1-t)),2*t+.05)
	box(120,122,400,149,Color("170f35"))
	box(120,122,400,3,PINK)
	var tally = clampf(page_age*1.6,0,1)
	var clean_points = int(not hurt)*500
	var escape_points = int(not escaped)*500
	var rows = [["%d wrecks"%(p.kills-wave_kills),score-wave_score-clean_points-escape_points],
		["Civilians safe",clean_points],["No escapes",escape_points],["Wave score",score-wave_score]]
	for i in 4:
		var y = 146+i*23
		label(rows[i][0],142,y,13,WHITE)
		label("%07d"%roundi(rows[i][1]*tally),397,y,13,YELLOW if i==3 else ICE)
	box(142,226,356,1,GREY)
	label("Total   %08d"%score,142,250,13,YELLOW)
	label("+%d coins"%coins_gained,386,250,12,ICE)
	label("%s   /   City %d   /   %d bullseyes   /   %d near misses"%[MODES[mode],hp,precision_hits,near_misses],320,288,11,ICE,true)
	if not reel.clip.is_empty(): button("watch","Replay",470,62,146,37)
	button("report","Run stats",24,62,150,37)
	if mode in [0,TOUR] and wave%5==0: button("bonus_race","Sprint",6,202,109,40)
	var grade = card.grade(true)
	box(34,125,68,57,INK)
	label("GRADE",68,141,10,ICE,true)
	label(grade,68,174,28 if p.lite else 28+roundi(6*exp(-page_age*6)),YELLOW,true)
	if screen=="win" and mode==TOUR:
		button("tour","World Tour",41,302,180,36)
	elif mode==ARENA:
		button("arena","Rivals",41,302,180,36)
	elif mode==REMATCH:
		button("paddock","Rematches",41,302,180,36)
	elif mode in [DAILY,WEEKLY,SECRET] or (mode==RUSH and victory):
		button("retry","Retry",41,302,180,36)
	elif screen=="win" or replay:
		button("tour" if screen=="win" else "map","World Tour" if screen=="win" else "City map",41,302,180,36)
	else:
		button("next","Next wave",41,302,180,36)
	button("garage","Garage",232,302,176,36)
	button("menu","Main menu",419,302,180,36)

func price(i):
	return [60,105,155,220,300,300][p.up[i]]
