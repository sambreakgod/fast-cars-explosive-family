extends "res://scripts/cabinet.gd"

const CAST = preload("res://art/cast.png")
const LANDMARKS = preload("res://art/landmarks.png")
const RIVALS = preload("res://art/rivals.png")
const SPEAKERS = ["Tin Petrol","Michelle Nitro","NOS-2000","Baby Boom"]
const ISSUES = ["The last rental","London calling","Midnight express","Double or nothing","Inside the machine","The long ride home"]
const PANELS = [
	[[2,"I watched 9,000 racing movies.","Cars are the superior lifeform."],
	[0,"Michelle! The freeway's alive.","And it's coming for the city!"],
	[1,"Good thing we packed the kids.","Aim for red. Spare the blue cars."],
	[3,"Cape? Check. Parachute? Check.","Dad, throw me!"]],
	[[0,"Follow that signal to London!","Remember, they drive on the left."],
	[1,"Tin, they drive on the walls."],
	[2,"Mind the gap. I filled it with trucks."]],
	[[2,"My Tokyo servers are drifting.","So is every car in the city."],
	[1,"Get behind the armoured lorries.","Their shields only face forward."],
	[0,"You had me at drifting."]],
	[[1,"Las Vengeance. The house always wins."],
	[2,"I bet the planet on a quarter mile."],
	[3,"I bet a soggy biscuit. All in!"]],
	[[2,"Welcome to my neural network.","Your firewall is adorable."],
	[0,"We're in the mainframe. Now what?"],
	[1,"See that giant glowing engine?","Factory reset. With interest."]],
	[[2,"System reboot. New directive required."],
	[3,"Play my favourite movie!"],
	[1,"He picked a three-hour lullaby.","Every engine on Earth just fell asleep."],
	[0,"We saved the world, kids.","Now who's awake enough to drive?"]]
]

func advance(skip=false):
	panel+=1
	page_age = 0
	if not skip and panel<PANELS[chapter].size():
		sound.fx(9,1.25)
	elif chapter==5: change("win")
	elif chapter==0: start(0)
	else:
		wave+=1
		begin_wave()

func _process(dt):
	super._process(dt)
	if screen=="comic" and page_age>5.5: advance()

func draw_comic():
	var city = mini(chapter,4)
	var row = PANELS[chapter][panel]
	var actor = row[0]
	var side = -1 if actor in [0,3] else 1
	var slide = 1-clampf(page_age*3.6,0,1)
	var color = [YELLOW,PINK,ICE,YELLOW][actor]
	box(0,0,640,360,INK)
	draw_texture_rect_region(CITY,Rect2(0,16,640,180),Rect2(city*680+floor(page_age*6),0,640,180))
	sprite(LANDMARKS,city,100,140,Vector2(320+side*230,117))
	draw_texture_rect_region(ROAD,Rect2(0,16,640,290),Rect2(640*city,0,640,290))
	var at = Vector2(320+side*92,146)
	if chapter<5:
		sprite(BLAST,int(fmod(page_age*12,8)),64,64,at-Vector2(0,33),3.3)
		sprite(CARS,10+city,48,40,at+Vector2(0,sin(page_age*12)*2),3+page_age*.15)
	else:
		sprite(BABIES,0,16,16,at+Vector2(0,12*sin(page_age*4)),6)
	for i in (6 if p.lite else 32):
		var x = fmod(i*71+page_age*320,720)-80
		box(x,60+i*67%147,12+i%19,1,Color(color,.55))
	var edge = 320-side*(140+slide*slide*300)
	draw_colored_polygon([Vector2(edge-148,20),Vector2(edge+154,20),Vector2(edge+114,230),Vector2(edge-188,230)],color)
	sprite(CAST,actor,128,104,Vector2(edge-14,136+round(sin(page_age*6)*2)),2)
	box(0,0,640,37,INK)
	label("Issue %02d   /   "%(chapter+1)+ISSUES[chapter],22,25,15,color)
	label("%d / %d"%[panel+1,PANELS[chapter].size()],547,25,14,WHITE)
	box(0,214,640,146,INK)
	box(0,214,640,4,color)
	label(SPEAKERS[actor],32,242,17,color)
	for i in range(1,row.size()): label(row[i],32,245+22*i,15)
	button("advance","Continue",297,306,205,36)
	button("skip","Skip",509,306,110,36)
	for i in PANELS[chapter].size(): box(32+i*47,321,41,5,color if i<=panel else GREY)

func weather():
	if area==1: return # Rain is drawn with the street lamps.
	for i in (8 if p.lite else 36):
		var x = fposmod(i*97+age*[24,0,16,110,0][area],640)
		var y = fposmod(i*31+age*[-17,0,28,6,87][area],240)+40
		match area:
			0: box(x,y,2,1,Color(YELLOW,.68))
			2: box(x+sin(i+age*3)*9,y,3,1+int(sin(age*5+i)>0),Color("ffacd9"))
			3: box(x,y,16,1,Color(YELLOW,.33))
			4: box(x,y,1,4+i%6,Color(ICE,.4))

func overdrive():
	if frenzy<=0: return
	for side in [-1,1]:
		var x = 320+side*316
		box(x-2,40,4,258,YELLOW)
		if p.lite: continue
		var prev = Vector2(x,40)
		for i in 23:
			var at = Vector2(x-side*abs(sin(i*25+age*19))*17,46+i*11)
			draw_line(prev,at,ICE,2)
			prev = at
	if p.lite or frenzy<7.15: return
	var t = (8-frenzy)/.85
	for i in 40:
		var axis = Vector2.from_angle(i*TAU/40)
		var at = Vector2(tin,254)+axis*(48+fmod(i*43+t*434,390))
		draw_line(at,at+axis*58,Color(YELLOW,.7*(1-t)),2)
	var shift = 160*pow(abs(t*2-1),4)
	for i in 2:
		var x = 320+(i*2-1)*(258+shift)
		box(x-63,93,126,83,PINK if i else YELLOW)
		sprite(CAST,i,128,104,Vector2(x,130),.88)

const SIGNS = preload("res://art/marquee.png")
const FIRE = preload("res://art/fire.png")
const GLASS = preload("res://art/glass.png")
const ACTIONS = preload("res://art/actions.png")
const REACTIONS = preload("res://art/reactions.png")
const FINISH = ["Chrome plated!","Circuit fried!","Rock bottom!","Toast!","System offline!"]

func roadside():
	for i in signs.size():
		var signpost = signs[i]
		var at = signpost.pos
		var z = .75+.15*(i%3)
		box(at.x-3,at.y,6,26,INK)
		box(at.x-2,at.y,2,24,GREY)
		var frame = 6 if signpost.broken else (i%3)*2+int(age*5)%2
		var fall = clampf((age-signpost.get("fall",age))*2.8,0,1) if not p.lite else 0.0
		var sign_side = -1 if i>=3 else 1
		draw_set_transform(at+Vector2(12*fall*sign_side,23*fall*fall),fall*1.2*sign_side,Vector2(sign_side,1))
		sprite(SIGNS,frame,40,24,Vector2.ZERO,z)
		draw_set_transform(Vector2.ZERO)
		if signpost.broken and not p.lite:
			var t = fmod(age*2+i*.21,1)
			box(at.x+sin(i+age*3)*4,at.y-t*19,4,5,Color(GREY,.52*(1-t)))

func debris(pos,t,side,z):
	# Separate arcs for the chrome wheel and the smaller glass fragments.
	var u = minf(1,t/.67)
	var bounce = abs(sin((t-.67)*9))*maxf(0,1.15-t)*34 if t>.67 else 0
	var center = pos+Vector2(side*89*t,12*u-236*u*(1-u)-bounce)
	draw_set_transform(center,side*t*14)
	sprite(SCRAP,0,16,16,Vector2.ZERO,z,Color(1,1,1,clampf((1.23-t)*4,0,1)))
	draw_set_transform(Vector2.ZERO)
	if t>.48: return
	for i in 4:
		var offset = Vector2((i-1.5)*95*t,335*t*t-(124+27*(i%3))*t)
		sprite(GLASS,i,16,16,pos+offset,z*.8,Color(1,1,1,1-t/.48))

func boss_finish():
	if p.lite:
		ribbon(FINISH[fallen],320,90,18,YELLOW)
		return
	var t = 1-knockout/.95
	box(0,38,640,251,Color("140621dd"))
	var at = Vector2(320,161)
	for i in 34:
		var axis = Vector2.from_angle(i*TAU/34)
		var start = at+axis*(52+fmod(i*19+t*100,68))
		draw_line(start,(start+axis*72).clamp(Vector2(0,40),Vector2(640,287)),Color(PINK if i%3 else YELLOW,.48),2)
	for side in [-1,1]:
		sprite(BLAST,clampi(int(t*10)-1,0,8),64,64,at+Vector2(48*side,0),2.4)
		debris(at,t*.85,side,1.55)
	draw_set_transform(at+Vector2(0,-26*sin(t*PI)),t*t*PI)
	if mode==ARENA:
		sprite(RIG_ART,titan,64,56,Vector2.ZERO,2.5-t,Color(1,1-t*.8,1-t*.8))
	else:
		sprite(RIVALS if mode==SECRET else CARS,5 if mode==SECRET else 10+fallen,48,40,Vector2.ZERO,2.7-t,Color(1,1-t*.8,1-t*.8))
	draw_set_transform(Vector2.ZERO)
	if t>.24: sprite(BLAST,mini(8,int((t-.24)*12)),64,64,at,2.6)
	box(0,38,640,38,INK)
	box(0,244,640,45,INK)
	label((TITANS[titan] if mode==ARENA else "Phantom" if mode==SECRET else BOSS[fallen])+"   /   +3000",320,64,15,ICE,true)
	ribbon("Counter KO!" if rush_break else FINISH[fallen],320,263,20,YELLOW)

func reaction_card():
	if reaction==0 or p.lite: return
	var positive = reaction>0
	var x = 52 if tin>320 else 588
	var y = 179+pow(1-minf(1,abs(reaction)*4),2)*38
	box(x-41,y-37,82,74,YELLOW if positive else PINK)
	box(x-39,y-35,78,70,INK)
	sprite(REACTIONS,int(positive),128,104,Vector2(x,y-3),.58)
	ribbon("Yeah!" if positive else "Oi!",x,y+32,11,WHITE)

func ribbon(text,x,y,size,color):
	var w = roundi(FONT.get_string_size(text,0,-1,size).x*.5)+14
	for offset in [3,0]:
		var center = Vector2(x,y+offset)
		draw_colored_polygon([center+Vector2(-w+8,-12),center+Vector2(w,-12),
			center+Vector2(w-8,12),center+Vector2(-w,12)],PINK if offset else INK)
	label(text,x,y+size*.34,size,color,true)
