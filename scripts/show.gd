extends "res://scripts/cabinet.gd"

const CAST = preload("res://art/cast.png")
const LANDMARKS = preload("res://art/landmarks.png")
const RIVALS = preload("res://art/rivals.png")
const SPEAKERS = ["Tin Petrol","Michelle Nitro","NOS-2000","Baby Boom"]
const ISSUES = ["The last rental","London calling","Midnight express","Double or nothing","Inside the machine","The long ride home",
	"Surf and turf","Gold rush","Hot pursuit","Parking ticket","Family forever","After credits"]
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
	[0,"We saved the world, kids.","Now who's awake enough to drive?"]],
	[[1,"Tin. The ocean just overtook us."],
	[2,"Miami is now a drive-through car wash.","Wax is compulsory."],
	[0,"Keep those two vans dry.","They're carrying our holiday luggage."]],
	[[0,"Dubai. Even the speed bumps are gold."],
	[1,"The sandstorm pushes cars right.","Watch the outside lane."],
	[2,"I bought the fast lane.","And all the other lanes."]],
	[[2,"Welcome to Motor Hell.","All roads lead to a service charge."],
	[3,"The road is lava! I love this game!"],
	[1,"Watch for the heat surge.","It gives every engine a kick."]],
	[[0,"We beat the machine. Again."],
	[1,"So where are our suitcases?"],
	[3,"Save both vans in every city.","I left my cape in one."]],
	[[1,"Six vans. Six suitcases.","One perfectly ordinary family."],
	[0,"Next year we take the train."],
	[3,"BreakGod Studios presents...","One very long nap."]],
	[[2,"Reboot complete. New obsession."],
	[0,"Please don't say trains."],
	[2,"All aboard."]]

]

func advance(skip=false):
	panel+=1
	page_age = 0
	if not skip and panel<PANELS[chapter].size():
		sound.fx(9,1.25)
	elif cinema:
		cinema = false
		change("theatre")
	elif chapter==10 and not skip: comic(11)
	elif chapter>=9: change("win")
	elif chapter>=6: change("drive")
	elif chapter==5: change("win")
	elif chapter==0:
		start(0)
		if opener:
			stock[opener] = mini(stock[opener]+1,capacity(opener))
			announce("Backup / "+ammo_name(opener))
			opener = 0
	else:
		wave+=1
		begin_wave()

func _process(dt):
	super._process(dt)
	if screen=="comic" and page_age>5.5: advance()

func draw_comic():
	var sequel = chapter>=6
	var city = mini(chapter-6,2) if sequel else mini(chapter,4)
	var row = PANELS[chapter][panel]
	if chapter==0 and panel==2 and not cinema:
		row = [1,"Choose one extra delivery!","Slot 3 or slot 5?"]
	if chapter==0 and panel==3 and opener:
		row = [3,"Slot %d packed!"%(opener+1),"Just sign here. In tyre smoke."]
	var actor = row[0]
	var side = -1 if actor in [0,3] else 1
	var slide = 1-clampf(page_age*3.6,0,1)
	var color = [YELLOW,PINK,ICE,YELLOW][actor]
	box(0,0,640,360,INK)
	var t = page_age if not p.lite else .66
	var x = 320+side*118
	var drift = round(19+18*sin(t*.92))
	draw_texture_rect_region(PANORAMA if sequel else CITY,Rect2(0,37,640,180),Rect2(city*680+drift,0,640,180))
	var car = [1,2,4][city] if sequel else city
	if panel%2==0:
		draw_texture_rect_region(TURNPIKE if sequel else ROAD,Rect2(0,36,640,290),Rect2(640*city,0,640,290))
		var approach = 1-exp(-t*2)
		var pos = Vector2(x+sin(t*3)*19,107+60*approach)
		for j in 12:
			var d = fmod(j*.37+t*1.4,1)
			var start = Vector2(x+(j-6)*(8+d*25),114+d*90)
			draw_line(start,start+Vector2(j-6,8)*d,color,2)
		sprite(IMPORTS if sequel else CARS,10+car+(city*16 if sequel else 0),48,40,pos,.7+1.82*approach)
		if t>1.6 and t<2.24 and not p.lite:
			sprite(BLAST,int((t-1.6)*13),64,64,pos-Vector2(46,6),1.8)
	else:
		box(0,164,640,52,INK)
		for j in 13: box(fposmod(54*j-t*254,694)-54,201,32,3,WHITE)
		for j in 9:
			var px = fposmod(j*86-t*105,720)-50
			box(px,124,4,42,INK)
			box(px-7,124,20,2,color)
		var speed = 1-exp(-t*3)
		var at = Vector2(x-245*(1-speed)+sin(t*4)*15,156+sin(t*13)*2)
		for j in 7:
			box(at.x-98-j*11,166+j*3,36+sin(t*24+j)*13,2,color)
		sprite(preload("res://art/collection.png"),10+car,128,56,at,1.88)
		sprite(BABIES,0,16,16,at+Vector2(34*sin(t*4),-63+12*cos(t*5)),2.3)
	if chapter==11:
		for j in 5:
			var train = fposmod(t*193-j*76,800)-80
			box(train,148,74,29,INK)
			for window in 6: box(train+6+window*11,152,7,9,ICE)
			box(train,166,73,3,PINK)
	var edge = 320-side*(140+slide*slide*300)
	draw_colored_polygon([Vector2(edge-148,20),Vector2(edge+154,20),Vector2(edge+114,230),Vector2(edge-188,230)],color)
	var mouth = [0,1,2,1,0,2,0,1][int(t*10)%8] if not p.lite and t<2.4 else 0
	var face = Vector2(edge-14,136+round(sin(t*6)*2))
	if mouth: sprite(preload("res://art/talk.png"),actor+4*(mouth-1),128,104,face,2)
	else: sprite(CAST,actor,128,104,face,2)
	box(0,0,640,37,INK)
	label("Reel %02d   /   "%(chapter+1)+ISSUES[chapter],22,25,15,color)
	label("%d / %d"%[panel+1,PANELS[chapter].size()],547,25,14,WHITE)
	box(0,214,640,146,INK)
	box(0,214,640,4,color)
	label(SPEAKERS[actor],32,242,17,color)
	for i in range(1,row.size()): label(row[i],32,245+22*i,15)
	button("advance","Continue",297,306,205,36)
	button("skip","Skip",509,306,110,36)
	if chapter==0 and not cinema and panel==2:
		button("supply2","Slot 3",14,306,124,36)
		button("supply4","Slot 5",145,306,139,36)
	else:
		draw_panels(color)

func draw_panels(color):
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
			var elapsed = age-signpost.fall
			for shard in 6:
				if elapsed>.66: break
				var point = at+Vector2((shard-2.5)*57*elapsed,285*elapsed*elapsed-(100+12*shard)*elapsed)
				draw_set_transform(point,elapsed*(8+shard))
				sprite(GLASS,shard%4,16,16,Vector2.ZERO,.74,Color(1,1,1,1-elapsed/.66))
				draw_set_transform(Vector2.ZERO)
			var t = fmod(age*2+i*.21,1)
			box(at.x+sin(i+age*3)*4,at.y-t*19,4,5,Color(GREY,.52*(1-t)))

func debris(pos,t,side,z):
	# Separate arcs for the chrome wheel and the smaller glass fragments.
	if moon: t*=.54
	var u = minf(1,t/.67)
	var bounce = abs(sin((t-.67)*9))*maxf(0,1.15-t)*34 if t>.67 else 0
	var center = pos+Vector2(side*89*t,12*u-236*u*(1-u)-bounce)
	draw_set_transform(center,side*t*14)
	sprite(SCRAP,0,16,16,Vector2.ZERO,z,Color(1,1,1,clampf((1.23-t)*4,0,1)))
	draw_set_transform(Vector2.ZERO)
	if t<1.13:
		# Spinning engine block, followed by two progressively shorter bounces.
		var flight = minf(t,.61)
		var height = 395*flight*(.61-flight)
		if t>.61:
			var hop = fmod(t-.61,.26)
			height = 540*hop*(.26-hop)*(.42 if t>.87 else 1.0)
		var block = pos+Vector2(-side*65*(1-exp(-2*t)),11-height)
		draw_set_transform(block,-side*minf(t,.87)*10)
		sprite(preload("res://art/v8.png"),0,24,20,Vector2.ZERO,z*.9,Color(1,1,1,clampf((1.13-t)*5,0,1)))
		draw_set_transform(Vector2.ZERO)
	if t>.48: return
	for i in 4:
		var offset = Vector2((i-1.5)*95*t,335*t*t-(124+27*(i%3))*t)
		sprite(GLASS,i,16,16,pos+offset,z*.8,Color(1,1,1,1-t/.48))

func boss_finish():
	if p.lite:
		ribbon(FINISH[fallen],320,90,18,YELLOW)
		return
	var elapsed = 1-knockout/.95
	# Hold the moment of impact in slow motion.
	var t = elapsed+.108*sin(TAU*elapsed)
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
		sprite(RIVALS if mode==SECRET else IMPORTS if mode==TOUR else CARS,5 if mode==SECRET else 10+fallen+(16*tour_city() if mode==TOUR else 0),48,40,Vector2.ZERO,2.7-t,Color(1,1-t*.8,1-t*.8))
	draw_set_transform(Vector2.ZERO)
	if t>.24: sprite(BLAST,mini(8,int((t-.24)*12)),64,64,at,2.6)
	box(0,38,640,38,INK)
	box(0,244,640,45,INK)
	label((KINGS[tour_city()] if mode==TOUR else TITANS[titan] if mode==ARENA else "Phantom" if mode==SECRET else BOSS[fallen])+"   /   +3000",320,64,15,ICE,true)
	ribbon("Counter KO!" if rush_break else FINISH[fallen],320,263,20,YELLOW)

func reaction_card():
	if reaction==0 or p.lite: return
	var positive = reaction>0
	var x = 52 if tin>320 else 588
	var y = 179+pow(1-minf(1,abs(reaction)*4),2)*38
	box(x-41,y-37,82,74,YELLOW if positive else PINK)
	box(x-39,y-35,78,70,INK)
	sprite(REACTIONS,int(positive),128,104,Vector2(x,y-3+sin(clock*18)*2),.58+.035*sin(clock*16))
	ribbon("Yeah!" if positive else "Oi!",x,y+32,11,WHITE)

func ribbon(text,x,y,size,color):
	var w = roundi(FONT.get_string_size(text,0,-1,size).x*.5)+14
	for offset in [3,0]:
		var center = Vector2(x,y+offset)
		draw_colored_polygon([center+Vector2(-w+8,-12),center+Vector2(w,-12),
			center+Vector2(w-8,12),center+Vector2(-w,12)],PINK if offset else INK)
	label(text,x,y+size*.34,size,color,true)
