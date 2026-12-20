extends "res://scripts/forever.gd"

const CUSTOM = preload("res://art/custom.png")
const TAIL = preload("res://art/tail.png")
const PARTS = preload("res://art/mods.png")
const PALETTE = ["Factory","Berry","Ice","Violet","Lime","Legend"]
const GLOW = [Color("4efff9"),Color("ff327b"),Color("ffdb36"),Color("89ff38")]
const FACTOR = [1,6,18,54]
const OPTIONS_PER_PART = [6,3,3,4]
var pit_note = ""
var pit_until = 0.0
var preview_car = 0

func part(i):
	return int(p.mods[preview_car])/FACTOR[i]%OPTIONS_PER_PART[i]

func pit_message(text):
	pit_note = text
	pit_until = clock+2.4

func owned():
	return ((p.cars|1) & (1<<preview_car))!=0

func race_select(id):
	match id:
		"showroom":
			preview_car = p.ride
			pit_until = 0
			change("showroom")
		"paddock":
			Circuit.weekly(p,Circuit.today())
			change("paddock")
		"older","newer":
			preview_car = posmod(preview_car+(1 if id=="newer" else -1),15)
			cursor = int(id=="newer")
			if owned():
				p.ride = preview_car
				profile.save()
			pit_until = 0
		"respray","aero","rim","neon":
			if not owned():
				pit_message("Wreck this model first")
				return true
			var slot = ["respray","aero","rim","neon"].find(id)
			cursor = slot+2
			var value = (part(slot)+1)%OPTIONS_PER_PART[slot]
			if slot==0 and value==5 and not (p.ribbons & (1<<(preview_car%3))):
				pit_message("Gold / Win "+Circuit.TRACKS[preview_car%3])
				value = 0
			p.mods[preview_car]+=(value-part(slot))*FACTOR[slot]
			profile.save()
		"course":
			race.track = (race.track+1)%3
			cursor = 6
		"bonus_race":
			preview_car = p.ride
			race.origin = screen
			race.track = (wave/5-1)%3
			beta.reset_sample()
			race.reset(p,false)
			change("race")
			sound.fx(27)
		"race_done": change(race.origin)
		"sprint","derby","race_retry":
			if not owned():
				pit_message("Wreck this model first")
				return true
			if id!="race_retry": race.origin = "showroom"
			beta.reset_sample()
			race.reset(p,race.derby if id=="race_retry" else id=="derby")
			change("race")
			sound.fx(27)
		"continue_race": change("race")
		"daily_cash":
			cursor = 0
			if Circuit.collect(p,profile,Circuit.today()): sound.fx(9)
		"contract_cash":
			cursor = 1
			Circuit.weekly(p,Circuit.today())
			if not p.paid and p.progress>=Circuit.QUOTAS[p.contract%3]:
				profile.earn(175)
				p.paid = true
				profile.save()
				sound.fx(9)
		"pilot":
			cursor = 2
			p.driver = (p.driver+1)%(1+mini(2,Circuit.rank(p)))
			profile.save()
		"revenge0","revenge1","revenge2","revenge3","revenge4":
			rematch = int(id.right(1))
			cursor = rematch+3
			if p.cars & (1<<(10+rematch)): start(REMATCH)
			else: sound.fx(12)
		_: return false
	return true

func showroom():
	var skyline = preview_car%5
	draw_texture_rect_region(CITY,Rect2(0,0,640,180),Rect2(skyline*680+20,0,640,180))
	box(0,0,640,45,INK)
	box(0,174,640,186,INK)
	for i in 9:
		box(0,174+i*i,640,1,Color("41235a"))
		draw_line(Vector2(90*i-70,174),Vector2(154*i-331,222),Color("523675"))
	label("Showroom",18,30,21,YELLOW)
	label("%s   /   %d XP"%[Circuit.RANKS[Circuit.rank(p)],p.xp],233,28,12,ICE)
	label("$%d"%p.coins,556,28,14,YELLOW,true)
	var accent = GLOW[part(3)]
	var available = owned()
	var at = Vector2(320,127+round(sin(clock*4)))
	var scale_car = 2.7
	if available:
		halo(at+Vector2(0,28),4,Color(accent,.5))
		for i in 5: box(163+i*7,196-i*2,314-14*i,2,Color(accent,.83-.15*i))
	sprite(CUSTOM,preview_car+15*part(0),128,56,at,scale_car,Color.WHITE if available else Color("302753"))
	if available:
		for x in [-40,35]:
			sprite(PARTS,part(2)*4+int(clock*6)%4,24,24,at+Vector2(x,14)*scale_car,scale_car)
		var height = part(1)*9
		var wing = at+Vector2(-125,-43-height)
		draw_line(wing+Vector2(10,0),at+Vector2(-104,-11),INK,7)
		box(wing.x-33,wing.y,66,7,INK)
		box(wing.x-33,wing.y,66,3,[GREY,YELLOW,PINK][part(1)])
	var model = MODELS[preview_car] if preview_car<10 else BOSS[preview_car-10]
	var rarity = "Legendary" if part(0)==5 else "Epic" if preview_car>=10 else "Rare" if preview_car>=6 else "Street"
	ribbon("%02d  /  "%(preview_car+1)+model+"  /  "+rarity,320,62,12,accent)
	button("older","Prev",11,105,103,51)
	button("newer","Next",526,105,103,51)
	var tip = "Steer A/D or drag   /   Space or tap NOS to ram"
	if not available: tip = "Locked / Destroy "+model+" on the freeway"
	elif clock<pit_until: tip = pit_note
	label(tip,320,218,11,WHITE,true)
	var parts = [PALETTE[part(0)],["Wing I","Wing II","Wing III"][part(1)],["Chrome","Gold","Rose"][part(2)],["Aqua","Pink","Gold","Lime"][part(3)]]
	for i in 4:
		var x = 14+i*154
		button(["respray","aero","rim","neon"][i],parts[i],x,241,150,36)
		label(["Paint","Spoiler","Wheels","Glow"][i],x+75,237,10,ICE,true)
	button("course",Circuit.TRACKS[race.track],12,282,205,34)
	button("sprint","Sprint",220,282,130,34)
	button("derby","Derby",353,282,122,34)
	button("paddock","Rewards",478,282,149,34)
	var time = p.laps[race.track]
	label("Best  "+("%.2fs"%(time*.001) if time else "--")+"   /   Derby  %.1fs"%(p.derby_ms*.001),17,341,11,ICE)
	button("menu","Main menu",420,320,204,34)

func paddock():
	heading("Pit crew")
	var task = p.contract%3
	button("daily_cash","Collected" if p.gift>=Circuit.today() else "Daily +50",14,72,162,39)
	button("contract_cash","Paid" if p.paid else "Week +175",181,72,172,39)
	button("pilot",Circuit.SKILLS[p.driver],358,72,268,39)
	label("%s  %d/%d"%[Circuit.GOALS[task],p.progress,Circuit.QUOTAS[task]],180,132,11,WHITE,true)
	label("%d XP  /  Shield 100  /  Nitro 300"%p.xp,488,132,10,ICE,true)
	label("Boss rematches   /   Collect the car first   /   +125 on first win",320,158,11,YELLOW,true)
	for i in 5:
		var x = 14+123*i
		button("revenge"+str(i),"",x,168,117,68)
		var unlocked = p.cars & (1<<(10+i))
		sprite(TAIL,10+i,96,56,Vector2(x+58,200),.87,Color.WHITE if unlocked else Color(.28,.25,.42))
		label("Won" if p.revenge & (1<<i) else "Fight" if unlocked else "Locked",x+58,250,10,ICE,true)
	for i in 4:
		var title = profile.TITLES[11+i]
		label(title,84+i*156,278,11,YELLOW if title in p.awards else GREY,true)
	button("showroom","Showroom",211,303,218,40)

func race_summary():
	var pit = screen=="pit"
	heading("Paused" if pit else "Finish line!" if race.won else "Derby over" if race.derby else "Time up" if race.health else "Totalled!")
	sprite(TAIL,p.ride+15*part(0),96,56,Vector2(320,121),1.7)
	label("%d metres   /   %.2fs   /   %d passed   /   %d smashed"%[race.distance,race.elapsed,race.passed,race.rams],320,193,12,WHITE,true)
	label("Drag to steer   /   NOS to ram" if pit else ("Record!   " if race.new_best else "")+"+$%d   /   %d XP total"%[race.reward,p.xp],320,225,14,ICE,true)
	label("Finish under 32s" if not race.derby else "Survive and smash",320,253,12,YELLOW,true)
	if pit: button("continue_race","Resume",24,290,188,45)
	button("race_retry","Retry",224 if pit else 112,290,188,45)
	button("race_done","Showroom" if race.origin=="showroom" else "Results",424 if pit else 332,290,193,45)
	if pit: button("feedback","Feedback",420,106,186,39)

func race_input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE: change("pit")
		elif e.keycode==KEY_SPACE: race.nitro(self)
		elif e.keycode==KEY_F: toggle_fullscreen()
		return
	if e is InputEventJoypadMotion or e is InputEventJoypadButton:
		race.pad_id = e.device
		if e is InputEventJoypadMotion:
			if e.axis==JOY_AXIS_LEFT_X: race.pad = e.axis_value
		elif e.pressed:
			if e.button_index in [JOY_BUTTON_START,JOY_BUTTON_B]: change("pit")
			elif e.button_index==JOY_BUTTON_A: race.nitro(self)
			elif e.button_index in [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT]:
				race.destination = clampf(race.destination+(1 if e.button_index==JOY_BUTTON_DPAD_RIGHT else -1),0,3)
		return
	if not (e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouseButton or e is InputEventMouseMotion): return
	var key = e.index if e is InputEventScreenTouch or e is InputEventScreenDrag else 99
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		if not e.pressed:
			if race.finger==key: race.finger = -1
			return
		if e.position.x>=565 and e.position.y<=64:
			change("pit")
			return
		if e.position.x>=483 and e.position.y>=284:
			race.nitro(self)
			return
		if race.finger!=-1: return
		race.finger = key
	if race.finger==key: race.destination = clampf((e.position.x-320)/130+1.5,0,3)

func road_strip(z):
	var v = z*z
	return Vector2(race.center(z),99+151*v)

func motorway():
	var track = race.track
	var accent = [PINK,ICE,YELLOW][track]
	var night = Color("110b29")
	var asphalt = [Color("242042"),Color("152449"),Color("352038")][track]
	var scroll = race.distance
	var city = [0,2,2][track]
	var sky = PANORAMA if track==2 else CITY
	draw_texture_rect_region(sky,Rect2(0,0,640,180),Rect2(680*city+20+round(18*sin(scroll*.005)),0,640,180))
	box(0,99,640,261,night)
	var left = Vector2.ZERO
	var right = Vector2.ZERO
	var segments = 20 if p.lite else 38
	for i in range(segments+1):
		var z = 1.19*i/segments
		var at = road_strip(z)
		var edge = Vector2(40+220*z*z,0)
		var a = at-edge
		var b = at+edge
		if i:
			draw_colored_polygon([left,right,b,a],asphalt)
			var width = 1+6*z*z
			var curb = WHITE if fmod(z*11+1-fmod(scroll*.13,1),1)<.45 else accent
			draw_line(left,a,curb,width)
			draw_line(right,b,curb,width)
			for side in [-1,1]:
				var rail = Vector2(side*width*3,-width*2)
				draw_line((left if side<0 else right)+rail,(a if side<0 else b)+rail,accent,2)
			# Road paint moves toward the player as distance increases.
			if fposmod(z*7-scroll*.085,1)<.53:
				for lane in [0.25,0.5,0.75]:
					draw_line(left.lerp(right,lane),a.lerp(b,lane),Color("bab2ef"),1+2*z*z)
		left = a
		right = b
	if not p.lite:
		for i in 48:
			var depth = fposmod(i*.371+scroll*.013,1.16)
			var pos = race.project(fposmod(i*.83,3.8)-.4,depth)
			var trail = Vector2((pos.x-320)*.045,3+depth*6)
			draw_line(pos,pos+trail,Color(accent,.18 if race.boost>0 else .08),1)
	for i in 8:
		var depth = fposmod(i*.15+scroll*.012,1.2)
		var pos = road_strip(depth)
		var size = .24+.86*depth*depth
		for side in [-1,1]:
			var billboard = pos+Vector2(side*(68+242*depth*depth),-26*size)
			if billboard.x< -50 or billboard.x>690: continue
			box(billboard.x-2,billboard.y,4,32*size,GREY)
			if i%3==1:
				box(billboard.x-2,billboard.y-50*size,4,51*size,GREY)
				var light = billboard-Vector2(0,50*size)
				box(light.x-13*size,light.y,26*size,4,WHITE)
				if not p.lite: halo(light,size,accent)
			else: sprite(SIGNS,track*2+int(clock*3)%2,40,24,billboard,size*1.55)
	if not race.derby and Circuit.LENGTH[track]-scroll<65:
		var z = 1-(Circuit.LENGTH[track]-scroll)/65.0
		var width = (80+440*z*z)/24
		var pos = road_strip(z)
		for j in 2:
			for k in 24: box(pos.x+(k-12)*width,pos.y+j*width*.4,width+.5,width*.4,WHITE if (j+k)%2 else INK)
	for i in range(race.traffic.size()-1,-1,-1):
		var car = race.traffic[i]
		var pos = race.project(car.lane,car.z)
		var size = .19+.85*car.z*car.z
		if car.kind<0:
			halo(pos,size,ICE)
			draw_circle(pos,18*size,INK)
			draw_arc(pos,18*size,0,TAU,18,ICE,2)
			sprite(BADGES,3,24,24,pos,size*1.35)
		else:
			box(pos.x-38*size,pos.y+18*size,76*size,7*size,INK)
			sprite(TAIL,car.kind,96,56,pos,size)
	for fx in race.wrecks:
		sprite(BLAST,mini(8,int(fx.life*16)),64,64,race.project(fx.lane,1)-Vector2(0,65*fx.life),2.1)
	draw_ride()
	box(0,0,640,39,INK)
	box(0,38,640,2,accent)
	label("DERBY" if race.derby else Circuit.TRACKS[track],12,24,13,YELLOW)
	label("%.1fs"%(race.elapsed if race.derby else maxf(0,32-race.elapsed)),216,25,16,WHITE)
	label("%d smashed"%race.rams if race.derby else "%04d / %d M"%[race.distance,Circuit.LENGTH[track]],328,25,13,ICE)
	for i in race.health: box(488+i*19,13,14,15,PINK)
	box(583,4,49,31,YELLOW)
	label("II",607,26,16,INK,true)
	if not race.derby: box(0,38,640*minf(1,scroll/Circuit.LENGTH[track]),3,YELLOW)
	box(0,292,640,68,INK)
	box(0,292,640,2,accent)
	label("%03d KM/H"%(race.speed*3.6),17,322,16,YELLOW)
	label("Drag or A/D",17,344,11,WHITE)
	label("NITRO   %d%%"%race.fuel,186,318,12,ICE)
	for i in 20: box(188+i*13,328,11,12,ICE if race.fuel>=5*(i+1) else Color("3d3157"))
	box(486,300,146,52,YELLOW if race.fuel>=50 else GREY)
	label("NOS",559,325,20,INK,true)
	label("SPACE",559,343,10,INK,true)
	if race.countdown>0:
		ribbon("Ram with NOS!" if race.derby else "Beat 32 seconds!",320,83,14,YELLOW)
		ribbon(str(ceili(race.countdown/.7)),320,168,22,WHITE)
	elif race.timer>0: ribbon(race.message,320,66,13,YELLOW)

func draw_ride():
	var pos = race.project(race.lane,1)
	var glow = GLOW[part(3)]
	var tint = Color(1,1,1,.52) if race.immunity>0 and int(clock*12)%2==0 else Color.WHITE
	halo(pos+Vector2(0,25),2,glow)
	box(pos.x-49,pos.y+29,98,4,glow)
	var angle = clampf((race.destination-race.lane)*.13,-.12,.12)
	draw_set_transform(pos,angle)
	sprite(TAIL,p.ride+15*part(0),96,56,Vector2.ZERO,1.21,tint)
	var wing = part(1)
	draw_texture_rect_region(PARTS,Rect2(-55,-30,110,36),Rect2(96*wing,24,96,32),tint)
	for side in [-1,1]:
		var x = side*45
		box(x-3,23,6,7,[GREY,YELLOW,PINK][part(2)])
		if race.boost>0:
			var length = 29+6*sin(clock*38)
			draw_colored_polygon([Vector2(31*side,19),Vector2(41*side,19),Vector2(38*side,19+length)],ICE)
			box(36*side-2,19,5,16,WHITE)
	draw_set_transform(Vector2.ZERO)

func toggle_fullscreen():
	var windowed = DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if windowed else DisplayServer.WINDOW_MODE_WINDOWED)
