extends "res://scripts/showroom.gd"

const LEVELS = ["music_level","fx_level","voice_level"]

func title_screen():
	draw_texture_rect(TITLE,Rect2(0,0,640,360),false)
	for n in 60:
		var x = fmod(193+n*73+clock*19,460)+180
		var y = 350-fmod(n*41+clock*(21+n%24),346)
		box(x,y,1+n%3,1,YELLOW if n%2 else PINK)
	for i in 3:
		var x = fmod(clock*(62+i*20)+83*i,201)-10
		box(x,316+i*3,11,2,INK)
		box(x+8,316+i*3,4,1,ICE)
	label("B R E A K G O D   S T U D I O S",156,21,10,ICE,true)
	draw_texture(LOGO,Vector2(10,27+round(2*sin(clock*2))))
	for i in 3:
		var x = 27+int(fmod(clock*120+i*28,260))
		box(x,79,11,1,WHITE)
	draw_colored_polygon([Vector2(0,108),Vector2(263,108),Vector2(219,360),Vector2(0,360)],Color("0b0727bc"))
	button("story","Story   /   %02d"%p.wave,23,117,163,36)
	button("map","Map",188,117,72,36)
	button("tour","World Tour",20,158,234,36)
	button("arcade","Arcade",17,199,234,36)
	button("garage","Garage",14,240,234,36)
	button("settings","Settings",11,281,234,36)
	draw_line(Vector2(14,326),Vector2(225,326),PINK,2)
	label("v%s   /   Beta ready"%beta.version,16,345,11,ICE)
	button("train","Learn to play",246,314,194,37)
	box(448,317,183,31,Color("0b0626de"))
	label("$ %06d"%p.coins,540,338,13,YELLOW,true)

func feedback_menu():
	heading("Beta feedback")
	label(beta.details(),320,89,12,ICE,true)
	label(beta.timing if beta.timing else "Play for a second to sample performance",320,111,11,WHITE,true)
	button("meter","Live FPS   /   "+("ON" if beta.overlay else "OFF"),178,123,284,35)
	label("GitHub opens a public issue draft with the details above.",320,182,11,YELLOW,true)
	label("Review before posting. Keep save codes private.",320,201,11,WHITE,true)
	button("bug_draft","Report bug",36,217,276,40)
	button("survey","Playtest survey",325,217,279,40)
	label(beta.note if beta.note else "No GitHub? Keep both forms offline.",320,281,11,ICE,true)
	button("local_form","Download forms" if OS.has_feature("web") else "Copy forms",36,298,276,39)
	button("beta_back","Back",325,298,279,39)

func menus():
	match screen:
		"menu": title_screen()
		"feedback": feedback_menu()
		"showroom": showroom()
		"paddock": paddock()
		"race": motorway()
		"pit","podium": race_summary()
		"arcade": arcade()
		"tour": tour_menu()
		"theatre": theatre()
		"street": street_menu()
		"arena": arena_menu()
		"lab": lab_menu()
		"career": career()
		"report": run_report()
		"survival": survival_menu()
		"highlight": play_highlight()
		"club": club()
		"backup": backup_screen()
		"gallery": gallery()
		"wardrobe": wardrobe()
		"missions": missions()
		"weapons": weapons()
		"controls": controls()
		"collection": collection()
		"trained":
			heading("Ready to roll!")
			sprite(CAST,3,128,104,Vector2(320,145),1.4)
			label("Protect cyan. Chain red. Keep the city safe.",320,239,13,ICE,true)
			button("story","Play",105,278,205,42)
			button("menu","Menu",330,278,205,42)
		"comic": draw_comic()
		"map": city_map()
		"clear","win": results()
		"pause","lost":
			heading("Paused" if screen=="pause" else "City fallen" if hp<=0 else "Boss escaped")
			label("%s     %08d     %d COINS"%[MODES[mode],score,p.coins],320,90,14,ICE,true)
			if screen=="pause":
				label("P2   /   Aim IJKL or right stick   /   Fire U or RT" if mode==DUO else "Tap crates or catch them on the bridge",320,116,12,WHITE,true)
				label("Move A/D   Aim + hold   Ammo 1-8   Space special",320,139,12,YELLOW,true)
				button("resume","Resume",210,168)
				button("retry","Restart",210,207)
			else:
				defeat()
				label("The family lives to drive another day.",320,132,12,WHITE,true)
				label(("Time "+stopwatch(age) if mode==SURVIVAL else "Wave %02d"%wave)+"   /   %d wrecks"%(p.kills-wave_kills),320,159,12,YELLOW,true)
				button("retry","Play again",210,186)
				button("report","Run stats",42,254,148,36)
			if mode==RANGE_MODE: button("lab","Baby Lab",210,254)
			else: button("menu","Main menu",210,254)
			if not reel.clip.is_empty(): button("watch","Replay",446,254,144,36)
			if screen=="pause": button("feedback","Feedback",442,166,160,35)
			if screen=="pause" and mode!=RANGE_MODE: button("mixer","Audio mixer",210,293)
			if screen=="pause" and mode not in [TRAIN,RANGE_MODE]: button("report","Run stats",42,254,148,36)
		"garage": garage()
		"scores":
			heading("Local records")
			for i in 5:
				label(MODES[i],125,88+i*19,14)
				label("%09d"%p.scores[i],396,88+i*19,14,YELLOW)
			label("Achievements    %d/15"%p.awards.size(),320,202,16,ICE,true)
			for i in 8:
				var name_ = profile.TITLES[i]
				label(name_,174+290*(i%2),230+19*(i/2),12,YELLOW if name_ in p.awards else GREY,true)
			button("menu","Back",210,312)
			button("career","Career",445,306,174,39)
		"settings":
			heading("Settings")
			button("mixer","Audio mixer",159,65,322,31)
			for i in 3:
				var key = ["assist","crt","lite"][i]
				button(key,["Touch assist","CRT lines","Reduced effects"][i]+("   ON" if p[key] else "   OFF"),159,99+i*34,322,31)
			button("difficulty","Difficulty / "+DIFFICULTIES[p.difficulty],159,201,322,31)
			button("fullscreen","Fullscreen",103,237,231,36)
			button("menu","Back",210,292)
			button("controls","Touch + FX",344,237,223,36)
			button("backup","Saves",449,289,144,36)
			button("padhelp","Gamepad",47,289,144,36)
			button("feedback","Feedback",486,100,149,37)
		"padhelp":
			heading("Controller")
			for i in 6:
				label(["D-pad   /   Browse menus","Left stick   /   Move      Right stick   /   Aim","A or RT   /   Fire       X   /   Grab crate","LB and RB   /   Change delivery","Y   /   Family First","Start   /   Pause      B   /   Back"][i],320,100+i*33,13,ICE if i%2 else WHITE,true)
			button("settings","Back",210,297,220,38)
		"mixer":
			heading("Audio mixer")
			button("sound","Master   "+("ON" if p.sound else "OFF"),188,68,264,33)
			for i in 3:
				var y = 119+i*54
				var amount = p[LEVELS[i]]
				label(["Music","Effects","Voices"][i],72,y+24,15,WHITE)
				button("less"+str(i),"-",187,y,64,36)
				for tick in 10:
					box(264+tick*15,y+10,12,16,ICE if p.sound and tick<amount else GREY)
				button("more"+str(i),"+",425,y,64,36)
				label(str(amount*10)+"%",504,y+24,15,YELLOW)
			label("Dialogue captions stay on",320,286,11,ICE,true)
			button(mixer_from,"Back",210,300,220,34)
		"challenges":
			heading("Challenges")
			for i in 3:
				var gate = [3,5,10][i]
				button("mode"+str(i+2),MODES[i+2]+("   /   Beat %d"%gate if p.best<=gate else ""),128,65+54*i,384,30)
				label(["More civilians. Watch the blast zone.","Limited deliveries. Make every shot count.","Marriage trouble. Watch for aim drift."][i],320,111+54*i,12,ICE,true)
			button("daily","Daily / "+RULES[p.daily_day%3],128,229,384,32)
			label("%s    Best %08d    /    Resets 00 UTC"%[MEDALS[p.medal],p.daily_best],320,281,12,YELLOW,true)
			button("menu","Back",48,303,163,39)
			button("club","Boss Rush / Missions / More",222,303,378,39)
		"credits":
			heading("BreakGod Studios")
			for i in 7:
				label(["Fast Cars  /  Explosive Family","An original arcade parody","NOS-2000 binged racing movies and declared war.","Tin Petrol and Michelle Nitro have a delivery to make.","Super babies parachute to safety after every blast.","Original pixel sprites, beats and sound design","Silkscreen by Jason Kottke   /   OFL"][i],320,90+i*25,12,YELLOW if i==0 else WHITE,true)
			button("menu","Back",210,298)
			for i in 3: button("dial"+str(i),["N","O","S"][i],214+73*i,263,66,31)
			label(cheat_message,320,347,10,ICE,true)

func select(id):
	if screen!="mixer": sound.fx(13)
	if id=="feedback":
		beta.begin(self)
		return
	if id=="beta_back":
		change(beta.origin)
		return
	if id in ["meter","bug_draft","survey","local_form"]:
		beta.action(id)
		return
	if race_select(id): return
	cursor = 0
	if id.begins_with("less") or id.begins_with("more"):
		var i = int(id.right(1))
		var up = id.begins_with("more")
		var key = LEVELS[i]
		p[key] = clampi(p[key]+(1 if up else -1),0,10)
		cursor = 1+i*2+int(up)
		sound.configure(p)
		if i==1: sound.fx(9)
		if i==2: sound.speak(0,3)
		profile.save()
		return
	if id.begins_with("leg"):
		var city = int(id.right(1))
		var first = city*10+1
		if p.route>=first:
			tour_play(p.tour if (p.tour-1)/10==city else first)
		else:
			cursor = city
			sound.fx(12)
	elif id.begins_with("reel"):
		var n = int(id.trim_prefix("reel"))
		if scene_open(n): comic(n,true)
		else:
			cursor = n%6
			sound.fx(12)
	elif id.begins_with("sample") or id in ["equip","research","costume","bank"]:
		lab_action(id)
	elif id.begins_with("titan"):
		var choice = int(id.right(1))
		if choice==3 and (p.crowns & 7)!=7:
			sound.fx(12)
			cursor = 3
			return
		titan = choice
		start(ARENA)
	elif id.begins_with("claim"):
		cursor = int(id.right(1))
		claim_task(cursor)
	elif id.begins_with("demo"):
		preview = int(id.right(1))
		cursor = preview
		page_age = 0
		sound.fx(preview)
	elif id.begins_with("city"):
		district = int(id.right(1))
		cursor = district
	elif id.begins_with("wave"):
		var selected = int(id.trim_prefix("wave"))
		if selected<=p.best: start(0,selected)
		else:
			cursor = 5+(selected-1)%10
			sound.fx(12)
	elif id.begins_with("up"):
		var i = int(id.right(1))
		if p.up[i]<5 and p.coins>=price(i):
			p.coins-=price(i)
			p.up[i]+=1
			garage_note = "Tier %d installed"%p.up[i]
			if i==6 and garage_from=="clear": hp = max_hp()
		else:
			garage_note = "Fully upgraded" if p.up[i]==5 else "Need $%d more"%(price(i)-p.coins)
			sound.fx(12)
		note_timer = clock+2
		cursor = i
		profile.save()
	elif id.begins_with("mode"):
		var i = int(id.right(1))
		if p.best>[3,5,10][i-2]: start(i)
		else: sound.fx(12)
	else:
		match id:
			"report":
				card.origin = screen
				change("report")
			"return_card": change(card.origin)
			"supply2","supply4":
				opener = int(id.right(1))
				advance()
			"dial0","dial1","dial2": dial(int(id.right(1)))
			"export_save","paste_save","check_save","undo_save","apply_save": transfer(id)
			"hair","shades","arm":
				p[id] = (p[id]+1)%3
				cursor = STYLE.find(id)
				profile.save()
			"artprev","artnext":
				poster = posmod(poster+(1 if id=="artnext" else -1),5)
				cursor = int(id=="artnext")
			"hidden":
				if p.secret: start(SECRET)
				else: sound.fx(12)
			"watch":
				reel.origin = screen
				change("highlight")
			"leave_clip": change(reel.origin)
			"paint":
				for step in range(1,6):
					var choice = (p.paint+step)%5
					if choice==0 or (choice==1 and p.lab_used==63) or (choice==2 and p.boss_wins>=10) or (choice==3 and p.duels>=3) or (choice==4 and p.prestige>0):
						p.paint = choice
						break
				profile.save()
			"theatre":
				cinema_page = int(screen=="tour")
				change("theatre")
			"flip": cinema_page = 1-cinema_page
			"range": start(RANGE_MODE)
			"survive": start(SURVIVAL)
			"pursuit": start(PURSUIT)
			"duo": start(DUO)
			"train": start(TRAIN)
			"rush": start(RUSH)
			"weekly": start(WEEKLY)
			"club":
				profile.weekly_reset(int(Time.get_unix_time_from_system()/86400))
				change(id)
			"collection":
				exhibit_from = screen
				exhibit = 0
				for i in 15:
					if p.cars & (1<<i):
						exhibit = i
						break
				change(id)
			"prev","forward":
				exhibit = posmod(exhibit+(1 if id=="forward" else -1),15)
				cursor = int(id=="forward")
			"sensitivity","large","lights","markers","guard":
				if id=="sensitivity": p.sensitivity = (p.sensitivity+1)%3
				else: p[id] = not p[id]
				cursor = ["large","sensitivity","lights","markers","guard"].find(id)
				profile.save()
			"map":
				district = ((wave if replay and screen=="clear" else p.wave)-1)/10
				change(id)
			"mixer":
				mixer_from = screen
				change(id)
			"fullscreen": toggle_fullscreen()
			"garage":
				if screen in ["collection","wardrobe"]:
					change(id)
					return
				note_timer = 0
				garage_from = screen
				change(id)
			"story":
				if p.wave==1: comic(0)
				else: start(0)
			"advance","skip": advance(id=="skip")
			"challenges":
				refresh_daily()
				change(id)
			"daily": start(DAILY)
			"difficulty":
				p.difficulty = (p.difficulty+1)%3
				cursor = 4
				profile.save()
			"endless": start(1)
			"retry": start(mode,wave if replay or mode==TOUR else 0)
			"resume": change("drive")
			"next":
				if mode==TOUR and wave%10==0:
					wave+=1
					begin_wave()
					comic(6+tour_city())
				elif mode==0 and wave%10==0: comic(wave/10)
				else:
					wave+=10 if mode==RUSH else 1
					begin_wave()
			"outfit":
				if p.paint: p.paint = 0
				else: p.outfit = (p.outfit+1)%profile.suit_count()
				cursor = 7
				profile.save()
			"sound","assist","crt","lite":
				p[id] = not p[id]
				sound.configure(p)
				cursor = ["sound","assist","crt","lite"].find(id)
				profile.save()
			_: change(id)

func pointer(pos,index,pressed,is_touch):
	if not pressed:
		if index==held: held = -1
		if index==dragging: dragging = -1
		return
	if screen!="drive":
		if previous!=screen: return
		for b in buttons:
			if b[0].has_point(pos):
				select(b[1])
				break
	elif pos.x>(570 if p.large else 590) and pos.y<(61 if p.large else 45):
		change("pause")
	elif pos.y>=(289 if p.large else 306):
		if pos.x>=495: activate()
		else: pick(clampi(int((pos.x-8)/60),0,7))
	elif intro>0 or knockout>0 or collect(pos):
		return
	elif is_touch and pos.y>237 and (abs(pos.x-tin)<38 or pos.y>278):
		if dragging!=-1: return
		dragging = index
		drag_offset = tin-pos.x if abs(pos.x-tin)<38 else 0
		tin = clampf(pos.x+drag_offset,40,600)
		drag_origin = tin
		drag_start = pos.x
	elif pos.y>=43 and held==-1:
		held = index
		aim = pos
		touch = is_touch
		fire()

func _input(event):
	if screen=="race":
		race_input(event)
		return
	var pad = event is InputEventJoypadButton or event is InputEventJoypadMotion
	if screen=="menu" and (not event is InputEventJoypadMotion or absf(event.axis_value)>.35):
		var wake = idle>=24
		idle = 0
		boot = 0
		if wake: return
	if screen=="drive" and mode==DUO:
		if event is InputEventKey and event.keycode==KEY_U:
			patrol.keyboard = event.pressed
			return
		if pad and event.device!=patrol.driver:
			if event.device==patrol.gunner:
				if event is InputEventJoypadButton and event.button_index==JOY_BUTTON_START and event.pressed:
					change("pause")
				else: patrol.pad(event)
			return
	if pad:
		event = pad_input(event)
		if event==null: return
	if screen=="backup" and code_field.has_focus() and event is InputEventKey and event.keycode!=KEY_ESCAPE:
		if event.pressed and event.keycode==KEY_ENTER: review_save(code_field.text)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var key = event.keycode
		if key==KEY_F: toggle_fullscreen()
		elif key==KEY_ESCAPE:
			cursor = 0
			if screen=="drive": change("pause")
			elif screen=="pause": change("drive")
			elif screen=="highlight": change(reel.origin)
			elif screen=="feedback": change(beta.origin)
			elif screen=="report": change(card.origin)
			elif screen=="pit": change("race")
			elif screen=="podium": change(race.origin)
			elif screen=="paddock": change("showroom")
			elif screen=="career": change("scores")
			elif screen in ["controls","backup","padhelp"]: change("settings")
			elif screen=="wardrobe": change("garage")
			elif screen=="gallery": change("wardrobe")
			elif screen=="collection": change(exhibit_from)
			elif screen in ["missions","weapons"]: change("club")
			elif screen=="club": change("challenges")
			elif screen=="mixer": change(mixer_from)
			elif screen=="garage": change(garage_from)
			elif screen=="comic": advance(true)
			else: change("menu")
		elif screen=="drive":
			if key>=KEY_1 and key<=KEY_8: pick(key-KEY_1)
			if key==KEY_SPACE: activate()
		elif buttons.size()>0 and previous==screen:
			if key in [KEY_UP,KEY_LEFT]: cursor = posmod(cursor-1,buttons.size())
			if key in [KEY_DOWN,KEY_RIGHT]: cursor = (cursor+1)%buttons.size()
			if key in [KEY_ENTER,KEY_SPACE]: select(buttons[cursor%buttons.size()][1])
	elif event is InputEventMouseMotion:
		hover = event.position
		if screen=="drive":
			aim = hover
			touch = false
		for i in buttons.size():
			if buttons[i][0].has_point(hover): cursor = i
	elif event is InputEventMouseButton and event.button_index==1:
		pointer(event.position,99,event.pressed,false)
	elif event is InputEventScreenTouch:
		pointer(event.position,event.index,event.pressed,true)
	elif event is InputEventScreenDrag:
		if event.index==dragging: tin = clampf(drag_origin+(event.position.x-drag_start)*[.72,1.0,1.36][p.sensitivity],40,600)
		if event.index==held:
			aim = event.position
			touch = true

func walker(pos):
	var x = int(pos.x)
	var y = int(pos.y)
	var stride = roundi(3*sin(clock*15))
	for side in [-1,1]:
		draw_line(Vector2(x,y),Vector2(x+side*stride,y+6),INK,3)
		box(x+side*stride-1,y+6,3,1,WHITE)
	box(x-3,y-7,7,9,INK)
	box(x-2,y-6,5,6,ICE)
	box(x-2,y-11,5,5,Color("ffac7b"))
	box(x-3,y-12,7,2,PINK)
	label("+",x,y-15,12,ICE,true)

func vehicle(c):
	if c.kind==WALK:
		walker(c.pos)
		return
	var z = (.72+.00215*(c.y-80))*(1.64 if c.boss else 1.0)
	var pos = c.pos
	var bad = hostile(c)
	if c.get("dance",0)>age:
		pos.y+=6*sin(age*15)
		box(pos.x-8,pos.y-23,16,3,Powers.COLORS[int(age*7)%6])
	if c.get("ice_until",0)>age: draw_arc(pos,22*z,0,TAU,24,ICE,3)
	var neon = PINK if bad else ICE
	if disco and bad and not p.lite: neon = Color.from_hsv(fmod(age*.35+c.lane*.12,1),.78,1)
	halo(pos+Vector2(0,14*z),z,Color(neon,.56))
	if c.hit>0 and not p.lite:
		pos = pos-Vector2(0,round(5*sin(c.hit*PI/.13)))
	if c.get("captain",false): z*=1.26
	var w = 20*z
	var y = pos.y+15*z
	var pulse = .5+.5*sin(age*10+c.lane)
	for k in 3:
		var edge = (3-k)*3*z
		box(pos.x-w-edge,y-1,w*2+edge*2,5+edge,Color(neon,.055+.06*pulse))
	if not p.lite and p.lights and ((mode==TOUR and tour_city()==0) or (mode!=TOUR and area in [1,2])):
		for side in [-1,1]:
			for n in 8:
				var ripple = sin(age*5+n*2+pos.x)
				var strip = pos+Vector2(side*13+ripple*2,19+n*3)*z
				box(strip.x-5,strip.y,10+4*ripple,2,Color(WHITE if n<2 else neon,.46-.05*n))
	if c.boost>0:
		for side in [-1,1]:
			var tail = pos+Vector2(12*side,-12)*z
			draw_line(tail,tail-Vector2(0,20+12*pulse),ICE,4)
			draw_line(tail,tail-Vector2(0,17+10*pulse),WHITE,2)
	box(pos.x-w,y-4,w*2,7,INK)
	box(pos.x-w,y,w*2,4,Color(neon,.38+.44*pulse))
	box(pos.x-w*.8,y+2,w*1.6,1,neon)
	if c.boost>0 or abs(c.goal-c.lane)>.2 or c.hp<c.maxhp:
		for n in (3 if p.lite else 8):
			var v = fmod(age*3+n*.13,1)
			var x = pos.x+(-1 if n%2 else 1)*(14+6*v)*z
			box(x,pos.y-(10+v*21)*z,4+v*3,5,Color(YELLOW if c.boost>0 else GREY,1-v))
	if c.boss and c.phase>0 and not c.has("rig"):
		var rig = c.kind-10+5*(c.phase-1)
		sprite(RIGS,rig,72,48,pos,z*(1+.22*maxf(c.morph,0)))
	if c.kind==14:
		for side in [-1,1]:
			sprite(CARS,7,48,40,pos+Vector2(17*side,-6)*z,z*.66)
	var tint = Color(2,2,2) if c.hit>0 else Color.WHITE
	if c.has("rig"):
		sprite(RIG_ART,c.rig,64,56,pos,z*(1+.13*maxf(c.morph,0)),tint)
	elif c.variant>=0:
		if c.variant==3:
			for side in [-1,1]: box(pos.x+side*11-2,pos.y+9,4,11+sin(age*24)*3,ICE)
			pos = pos+Vector2(0,3*sin(age*6))
		sprite(RIVALS,c.variant,48,40,pos,z,tint)
		if c.variant==0: box(pos.x-7,pos.y-12*z,14,3,ICE if int(age*10)%2 else PINK)
		if c.variant==1 and fmod(c.time,3.2)>2.55: label("!",pos.x,pos.y-17,16,YELLOW,true)
	elif mode==TOUR:
		sprite(IMPORTS,(c.kind if bad else CIV)+16*tour_city(),48,40,pos,z,tint)
	else: sprite(CARS,c.kind if bad else CIV,48,40,pos,z,tint)
	if c.variant<0 and not c.boss and c.kind in [0,1,3,4,7,8,9]:
		sprite(preload("res://art/intake.png"),0 if p.lite else int(age*4+c.lane)%4,48,40,pos,z,tint)
	if c.get("reverse",0)>age: label("REV",pos.x,pos.y+26*z,10,YELLOW,true)
	if c.get("captain",false): label("Captain",pos.x,pos.y-29*z,10,YELLOW,true)
	if c.has("armor"):
		if c.armor>0:
			draw_arc(pos,21*z,0,TAU,22,ICE,2)
			for side in [-1,1]: box(pos.x+side*16*z-2,pos.y-9*z,5,18*z,GREY)
		label("VAN",pos.x,pos.y+22*z,9,ICE,true)
	if c.get("ghost",false):
		draw_arc(pos,22*z,0,TAU,18,Color(ICE,.66),2)
	if bad and not p.lite:
		var glint = fmod(age*1.2+c.lane*.25,2.5)
		if glint<1:
			var shine = pos+Vector2(-12+glint*22,-7)*z
			draw_line(shine,shine+Vector2(4,-5)*z,Color(ICE,.7),2)
	if c.hp<c.maxhp:
		box(pos.x-w,pos.y-22*z,2*w,3,INK)
		box(pos.x-w,pos.y-22*z,2*w*c.hp/c.maxhp,2,YELLOW)
		draw_polyline([pos+Vector2(-5,-7),pos+Vector2(0,-3),pos+Vector2(-3,2)],INK,2)
		if not p.lite:
			var loss = 1.0-float(c.hp)/c.maxhp
			for n in int(9*loss):
				var spark = pos+Vector2(12*sin(n*23),-8-fmod(age*41+n*7,23))*z
				box(spark.x,spark.y,3,3,Color(GREY,.64))
		if c.hp<=c.maxhp*.5:
			sprite(FIRE,int(age*12)%4,24,32,pos+Vector2(6,-11)*z,.56*z)
			draw_polyline([pos+Vector2(-5,-7),pos+Vector2(-10,-4),pos+Vector2(-14,-5)],ICE,1)
	if bad:
		for side in [-1,1]:
			box(pos.x+side*12*z-2,pos.y+7*z,4,2,WHITE if sin(age*12)>.5 else PINK)
		var top = pos-Vector2(0,23*z+sin(age*6))
		draw_polyline([top-Vector2(4,3),top,top+Vector2(4,-3)],YELLOW if c.boss else PINK,2)
	else:
		box(pos.x-15,pos.y-21*z-8,30,11,INK)
		label("SAFE",pos.x,pos.y-21*z,9,ICE,true)
	if p.markers:
		var marker = pos+Vector2(-23 if bad else 23,0)*z
		draw_circle(marker,9,INK)
		if bad:
			for side in [-1,1]:
				var diagonal = Vector2(4,4*side)
				draw_line(marker-diagonal,marker+diagonal,YELLOW,3)
		else: draw_arc(marker,5,0,TAU,14,WHITE,3)
	if c.shield: draw_arc(pos,24*z,0,PI,16,ICE,3)
	if c.stun>0: label("ZZZ",pos.x,pos.y,12,ICE,true)
	if c.warn and mode in [RUSH,ARENA,REMATCH]: draw_arc(c.pos,15,0,TAU,16,ICE if c.action<.48 else YELLOW,2)
	if c.warn: label("!!",pos.x,pos.y-28*z,16,YELLOW,true)

func effects_draw():
	# Keep the main blast and parachutes visible when dozens of wrecks overlap.
	var crowded = effects.size()>40
	var budget = 8 if p.lite else 11 if crowded else 18
	var labels_left = 5 if p.lite else 6 if crowded else 12
	for e in effects:
		var t = e.life
		if t<0: continue
		var pos = e.pos
		if e.text!="":
			if labels_left<=0: continue
			labels_left-=1
			var offset = clampf(pos.x,55,585)
			label(e.text,offset,maxf(78,pos.y-14-26*t),11,YELLOW if e.text.begins_with("+") else PINK,true)
			continue
		if e.baby in [5,7] and t<.55:
			draw_arc(pos,6+e.size*t*2,0,TAU,40,Color(ICE,1-t),3)
		if t<.62 and e.size and (budget>0 or e.baby>=0):
			budget-=1
			var scale_fx = e.size/(23.0 if e.baby<0 else 27.0)
			if t<.22:
				halo(pos,scale_fx*2.5,Color(YELLOW,.9*(1-t/.22)))
				draw_arc(pos,scale_fx*(6+t*130),0,TAU,24,Color(YELLOW,1-t/.22),3)
			sprite(BLAST,mini(8,int(t*14.5)),64,64,pos,scale_fx)
			if not p.lite and t<.38 and budget>=12 and e.baby<0:
				for spark in 9:
					var ray = Vector2.from_angle(spark*2.4+pos.x)
					var tip = pos+ray*(9+t*(83+spark*11))*scale_fx+Vector2(0,t*t*180)
					draw_line(tip-ray*6,tip,Color(YELLOW if spark%2 else WHITE,1-t/.38),2)
			if e.baby<0 and not p.lite and budget>8:
				for i in 7:
					var axis = Vector2.from_angle(i*2.4+pos.x)
					var at = pos+axis*t*148+Vector2(0,370*t*t-95*t)
					if at.y>284: continue
					if i<3:
						draw_set_transform(at,t*(9+6*i))
						sprite(SCRAP,i,16,16,Vector2.ZERO,1.0 if e.size>60 else .72)
						draw_set_transform(Vector2.ZERO)
					else:
						draw_line(at,at-axis*8,YELLOW,2)
						draw_line(at,at-axis*3,WHITE,2)
		if e.baby>=0 and t>.22:
			var f = pos+Vector2(sin(t*6)*10,-54*sin(t*2.35))
			if e.baby==8: walker(f)
			elif e.baby>=9: portrait(e.baby,int(t*6)%4,f,.88)
			else: sprite(BABIES,e.baby,16,16,f,.8)
			for side in [-1,1]:
				draw_line(f+Vector2(4*side,-3),f+Vector2(side*10,-13),WHITE)
			draw_arc(f-Vector2(0,13),9,PI,TAU,10,PINK,4)
			box(f.x-9,f.y-16,19,3,WHITE)

func hud():
	box(0,0,640,38,INK)
	box(0,37,640,1,Color("694592"))
	var left = remaining+int(boss_pending)
	for c in cars:
		if c.kind<CIV: left+=1
	for item in [["Score",16,"%08d"%score],["Best",124,"%08d"%best_score()],["Time",229,stopwatch(age)] if mode==SURVIVAL else ["Wave",232,"%02d"%wave],["Live" if mode in [RANGE_MODE,SURVIVAL] else "Left",300,str(left)],["Combo",346,"x%d"%multiplier()],["City",423,str(hp)]]:
		label(item[0],item[1],13,10,ICE)
		label(item[2],item[1],31,12 if item[1]<200 else 14,WHITE if item[1]!=346 else YELLOW)
	box(467,18,113,10,Color("42204b"))
	box(467,18,113.0*hp/max_hp(),10,ICE if hp>30 else PINK)
	for i in 10: box(467+i*11,18,1,10,INK)
	if p.large: box(584,3,48,33,Color("503766"))
	for i in 2: box(604+i*8,11,5,16,YELLOW)
	box(0,289,640,71,INK)
	label(ammo_name(ammo),12,301,10,YELLOW)
	if mode==TOUR:
		var report = FORECAST[tour_city()] if storm() else "Storm in %ds"%ceili(10-fmod(age,16))
		var status = "Convoy %d/2   /   "%rescued+report
		label(quote if boss_car!=null and quote_time>0 else status,165,301,10,ICE if not storm() else YELLOW)
	elif mode==SURVIVAL: label("Boss in "+stopwatch(maxi(0,(powers.last_boss+1)*180-int(age)))+"   /   Perks "+str(powers.minute)+"   /   No repairs",174,301,11,ICE)
	elif mode==RANGE_MODE: label("Range   /   Unlimited shots   /   Pause to exit",173,301,11,ICE)
	elif street() and quote_time>0 and (quote.begins_with("Axel") or quote.begins_with("Clutch")): label(quote,166,301,10,YELLOW)
	elif mode==DAILY: label("Stock gear   /   "+RULES[p.daily_day%3],175,301,11,ICE)
	elif street(): label("Bounties  %02d     /     "%patrol.count+("P2   IJKL + U   /   RT" if mode==DUO else "Stop the wanted racers"),165,301,11,ICE)
	elif mode==WEEKLY: label(WEEK_TASKS[p.week%3]+("   %d/8"%precision_hits if p.week%3==2 else "   Failed" if (hurt if p.week%3==0 else escaped) else "   OK"),165,301,11,ICE)
	elif turbo>0: label("Rapid fire   %.1f sec"%turbo,165,301,11,ICE)
	elif mode==4 and fmod(age,12)>7: label("Warning! Aim drift",165,301,11,PINK)
	elif quote_time>0: label(quote,154,301,10,ICE)
	elif mode in [RUSH,ARENA,REMATCH]: label("Hit yellow for damage / cyan to cancel",172,301,10,ICE)
	else: label("Red arrow = hostile   /   SAFE = protect",174,301,10,ICE)
	for i in 8:
		var x = 8+60*i
		if p.large: box(x-1,304,59,54,Color("573375"))
		box(x,307,56,45,Color("30214e") if i!=ammo else Color("81406a"))
		box(x,307,56,2,YELLOW if i==ammo else GREY)
		portrait(weapon(i),int(age*7)%4 if i==ammo else 0,Vector2(x+27,326+int(sin(age*5+i)*2)),1.55,Color.WHITE if stock[i]!=0 else Color(.4,.4,.45))
		if not touch and not p.large: label(str(i+1),x+3,320,9,WHITE)
		if touch or p.large:
			box(x+3,338,50,13,INK)
			if i==ammo:
				box(x,309,2,43,YELLOW)
				box(x+54,309,2,43,YELLOW)
		label("INF" if stock[i]<0 else str(stock[i]),x+28,349,13 if touch or p.large else 11,YELLOW if stock[i]!=0 else GREY,true)
		if ammo==i and cooldown>0: box(x,350,56*cooldown/.8,2,PINK)
	box(496,307,133,45,Color("40204d") if power<100 else PINK)
	label("Family First",562,322,12,YELLOW,true)
	box(504,328,117,6,INK)
	box(504,328,117*(frenzy/8 if frenzy>0 else power/100),6,ICE)
	label("%.1f SEC"%frenzy if frenzy>0 else ("TAP" if touch else "SPACE") if power>=100 else "%d%%"%power,562,348,11,WHITE,true)
	if slow_finish>0:
		box(0,38,640,12,INK)
		box(0,277,640,12,INK)
		ribbon("Last ride    x%d"%multiplier(),320,71,16,YELLOW)
		draw_arc(last_hit,26+(1-slow_finish/.72)*62,0,TAU,36,Color(ICE,slow_finish),2)
		return
	if mode==TRAIN:
		practice_hud()
		return
	if knockout>0:
		boss_finish()
		return
	if boss_car!=null:
		boss_hud()
	elif intro>0: boss_intro()
	elif banner_time>0:
		ribbon(banner,320,53,15 if banner.length()<35 else 12,YELLOW)
	if intro<=0 and boss_car==null and banner_time<=0:
		box(8,43,125,17,INK)
		label("Streak +25 coins" if streak_won else "Streak %d / %d"%[streak,streak_goal],70,55,10,YELLOW if streak_won else ICE,true)
	if combo_time>0 and intro<=0:
		var x = 121-150*pow(maxf(0,combo_time-1.22)/.23,2)
		var size = 12+roundi(3*maxf(0,combo_time-1))
		ribbon("%s x%d"%[combo_text,multiplier()],x,85,size,ICE)

func boss_hud():
	var c = boss_car
	box(120,39,400,29,INK)
	var title = KINGS[tour_city()] if mode==TOUR else TITANS[titan] if mode==ARENA else "Phantom" if mode==SECRET else BOSS[c.kind-10]
	if c.time<1.5 and mode not in [ARENA,TOUR]: title = "Boss / "+title
	label(title,128,52,11 if title.length()>20 else 12,YELLOW)
	var status = boss_warning if c.warn else "Stage %d   %d HP"%[c.phase+1,ceili(c.hp)]
	label(status,436,52,11,PINK if c.warn else ICE,true)
	box(128,56,384,8,Color("502043"))
	box(128,56,384*c.hp/c.maxhp,8,PINK)
	box(128,56,384*c.hp/c.maxhp,2,Color("ffb995"))
	for i in range(1,12): box(128+i*32,56,2,8,INK)
	if c.warn:
		for x in [111,524]:
			box(x,39,5,29,YELLOW if int(age*8)%2 else PINK)

func draw_family():
	var at = Vector2(tin,243)
	var pose = int(age*3)%2
	if not p.lite: at.y+=round(sin(age*4)*1.4-4*sin(maxf(0,throw_time)*PI/.31))
	if walk_time>0: pose = [2,3,4,3][int(walk_time*12)%4]
	if throw_time>0: pose = 5+clampi(int((.31-throw_time)*10),0,2)
	if frenzy>0:
		draw_arc(at,42,age*5,age*5+5,22,YELLOW,3)
	var tint = Color.WHITE
	# Keep approaching traffic and pedestrians visible through the foreground.
	for c in cars:
		if c.pos.y>195 and abs(c.pos.x-tin)<48:
			tint.a = .42
			break
	var zoom = 1.18+(.038*sin(PI*throw_time/.31) if throw_time>0 and not p.lite else 0.0)
	sprite(hero_sheet(),hero_index()+pose,80,86,at,zoom,tint)
	if pose<2 and p.paint<3:
		sprite(preload("res://art/harness.png"),0 if p.lite else int(age*7)%4,80,86,at,zoom,tint)
	trim(pose,at,zoom,tint)
	if throw_time<=0:
		portrait(weapon(ammo),int(age*6)%4,at+Vector2(0,-43+sin(age*7)*2),1.0,tint)

func draw_district():
	var drift = round(sin(age*.35)*5)
	for side in [0,1]:
		var x = 1+drift if side==0 else 473-drift
		draw_texture_rect_region(DISTRICT,Rect2(x,63,164,158),Rect2((area+side*5)*164,0,164,158))
		for i in 4:
			var train = fmod(age*58+i*28,210)-30
			if train<0 or train>137: continue
			var start = x+train if side==0 else x+137-train
			box(start,122,26,10,INK)
			box(start,122,26,1,PINK)
			for j in 4: box(start+3+j*6,125,3,3,ICE)

func freeway():
	var shake = 2 if flash>0 and not p.lite else 0
	draw_set_transform(Vector2(sin(clock*180),cos(clock*160))*shake)
	draw_texture_rect_region(PANORAMA if mode==TOUR else CITY,Rect2(0,0,640,180),Rect2((tour_city() if mode==TOUR else area)*680+20+round(sin(age*.23)*17),0,640,180))
	for i in 24:
		box((i*91)%640,44+((i*43)%46),2,1,Color(ICE,.5+.49*sin(age*4+i)))
	if mode==TOUR:
		draw_texture_rect_region(TURNPIKE,Rect2(0,0,640,290),Rect2(640*tour_city(),0,640,290))
		tour_weather()
	else:
		draw_district()
		sprite(LANDMARKS,area,100,140,Vector2(124,113))
		draw_texture_rect_region(ROAD,Rect2(0,0,640,290),Rect2(640*area,0,640,290))
		weather()
	if street(): patrol_sky()
	else: sky_traffic()
	if not p.lite and p.lights and ((mode==TOUR and tour_city()==0) or (mode!=TOUR and area in [1,2])):
		for i in 19:
			var y = 103+(i*37)%162
			var x = lane_x(i%6,y)+14*sin(i*23)
			for j in 4:
				var wobble = sin(age*3+j+i*8)
				box(x-14+4*wobble,y+j*2,27-abs(j-2)*6+wobble*4,1,Color(ICE if i%2 else PINK,.13+.07*wobble))
	roadside()
	flyovers()
	for side in [-1,1]:
		for i in 3:
			var y = 106+i*47
			var x = 320+side*(242+i*38)
			box(x,y-41,3,42,INK)
			box(x-12,y-41,26,3,INK)
			box(x-10,y-40,22,2,ICE)
	if area==1 and mode!=TOUR:
		for i in (36 if p.lite else 110):
			var at = Vector2(fposmod(i*79-age*60,640),fmod(i*17+age*193,288))
			draw_line(at,at+Vector2(-2,6),Color(ICE,.35))
	field_art()
	draw_wrecks()
	cars.sort_custom(func(a,b):return a.y<b.y)
	for c in cars: vehicle(c)
	draw_family()
	for s in shots:
		var t = s.life/s.time
		var location = arc_position(s,t)
		if s.stick==null:
			for n in range(1,3 if p.lite else 6):
				var prior = arc_position(s,maxf(0,t-.055*n))
				box(prior.x,prior.y,6-n,6-n,Color(Color.from_hsv(fmod(age+n*.15,1),.85,1) if p.daily_gold else ICE if s.id==4 or s.get("air",false) else YELLOW,.85-.13*n))
			draw_arc(s.end,9+5*(1-t),0,TAU,16,Color(ICE if s.get("air",false) else YELLOW,.75),1)
		if s.id==4: draw_line(s.from,location,ICE,2)
		if s.id==3 and s.stick!=null: draw_arc(location,11+sin(t*30)*4,0,TAU,16,PINK,2)
		var tilt = .45 if s.id>=9 else [0.25,0.65,0.12,0.5,0.7,0.3,6.28,0.04][s.id]
		draw_set_transform(location,tilt*(t if s.id==6 else sin(t*TAU)))
		if s.has("lock"):
			draw_set_transform(location,(s.end-s.from).angle())
			box(-11,-2,8,4,YELLOW)
			box(-6,-3,12,6,INK)
			box(-5,-2,9,4,WHITE)
			box(4,-1,4,2,PINK)
		else: portrait(s.id,int(t*6)%4,Vector2.ZERO,(1.7 if s.id==2 else 1.1)+sin(PI*t)*.45)
		draw_set_transform(Vector2.ZERO)
	effects_draw()
	if hit_timer>0 and not p.lite:
		var u = 1-hit_timer/.16
		for i in 10:
			var axis = Vector2.from_angle(i*TAU/10+age)
			draw_line(impact_at+axis*(8+u*24),impact_at+axis*(25+u*18),Color(WHITE,1-u),2)
	overdrive()
	if flash>0 and not p.lite: box(0,0,640,290,Color(WHITE,.12))
	draw_set_transform(Vector2.ZERO)
	for item in drops:
		var index = 2+mini(item.kind,2)
		var pos = item.pos+Vector2(0,2*sin(item.life*8))
		draw_arc(pos,15,0,TAU,16,INK,3)
		sprite(BADGES,index,24,24,pos,1.15)
	if screen=="highlight":
		if knockout>0: boss_finish()
		return
	reaction_card()
	var mark = target()
	if touch and held>=0 and p.assist:
		draw_line(aim,mark,Color(ICE,.7),2)
		draw_arc(mark,17,0,TAU,16,Color(INK,.8),3)
	if cooldown>0:
		draw_arc(mark,15,-PI/2,-PI/2+TAU*minf(1,cooldown/.8),24,ICE,2)
	var selected = weapon(ammo)
	if civilian_risk(mark,selected):
		draw_arc(mark,18,0,TAU,20,PINK,2)
		ribbon("Guard" if p.guard and touch else "Civilian!",clampf(mark.x,60,580),clampf(mark.y-25,86,254),11,YELLOW)
		if p.markers: draw_line(mark-Vector2(12,-12),mark+Vector2(12,-12),WHITE,2)
	if (ammo>0 or (touch and held>=0)) and selected!=7 and selected!=1:
		draw_arc(mark,radius(selected),0,TAU,32,Color(ICE,.4),1)
	if selected==1:
		for side in [-1,1]:
			draw_arc(mark+Vector2(side*(22+.1*(mark.y-80)),0),8,0,TAU,12,YELLOW,1)
	for i in 4:
		var angle = i*PI/2+age
		draw_arc(mark,12,angle,angle+.93,6,YELLOW,2)
	box(mark.x-1,mark.y-1,3,3,WHITE)
	if street(): patrol_overlay(mark)
	hud()

func _draw():
	buttons.clear()
	if previous!=screen:
		cursor = 0
		previous = screen
	if screen=="menu" and boot>0:
		studio()
		return
	if screen=="menu" and idle>=24:
		marquee_demo()
		return
	if screen in ["drive","pause","lost"]: freeway()
	elif screen not in ["menu","win","clear","garage","map","comic","race","showroom"]:
		draw_texture_rect(TITLE,Rect2(0,0,640,360),false)
	if screen!="drive": menus()
	if screen in ["drive","race"]:
		if beta.overlay and beta.timing:
			box(6,42,84,28,INK)
			label("%d FPS"%beta.fps,48,53,10,ICE,true)
			label("%.1f ms"%beta.worst_ms,48,66,10,YELLOW,true)
	elif screen!="menu":
		var x = 310 if screen in ["map","collection"] else 435 if screen=="comic" else 10
		var y = 340 if screen in ["garage","highlight"] else 53 if screen=="showroom" else 6
		box(x,y,69,18,INK)
		label("v"+beta.version,x+34,y+13,11,ICE,true)
	if not notices.is_empty() and screen in ["drive","clear","win","missions","podium"] and intro<=0 and knockout<=0:
		var y = 65 if screen=="podium" else 272 if screen=="drive" else 83 if screen=="missions" else 110
		ribbon("Unlocked  /  "+notices[0],320,y,11,YELLOW)
	if page_age<.16 and not p.lite and screen not in ["pause","drive","lost"]:
		var edge = 780*page_age/.16
		draw_colored_polygon([Vector2(edge-55,0),Vector2(edge+5,0),Vector2(edge-69,360),Vector2(edge-129,360)],Color(ICE,.24))
	if p.crt:
		for y in range(0,360,2): box(0,y,640,1,Color(0,0,0,.16))

func boss_intro():
	box(0,38,640,251,Color("06041ed9"))
	var shift = 0 if p.lite else int(640*pow(maxf(0,(intro-1.24)/.41),3))
	draw_set_transform(Vector2(shift,0))
	draw_colored_polygon([Vector2(0,105),Vector2(640,75),Vector2(640,219),Vector2(0,249)],PINK)
	draw_colored_polygon([Vector2(0,109),Vector2(640,79),Vector2(640,215),Vector2(0,245)],INK)
	for i in 28:
		var x = fposmod(i*107-clock*260,680)-40
		box(x,113+i*4,12+i%5*6,1,Color("352253"))
	var at = Vector2(153,169)
	if not p.lite:
		at.y+=round(4*sin(clock*21))
		for side in [-1,1]:
			sprite(FIRE,int(clock*13)%4,24,32,at+Vector2(62*side,-28),2.6)
		draw_line(at+Vector2(-137,49),at+Vector2(128,49),ICE,3)
	if mode==ARENA:
		sprite(RIG_ART,titan,64,56,at,2.7)
	else:
		sprite(RIGS,area+5,72,48,at,3)
		sprite(RIVALS if mode==SECRET else IMPORTS if mode==TOUR else CARS,5 if mode==SECRET else 10+area+(16*tour_city() if mode==TOUR else 0),48,40,at,3)
	label("BOSS   /   WAVE %02d"%wave,294,132,13,ICE)
	label(KINGS[tour_city()] if mode==TOUR else TITANS[titan] if mode==ARENA else "Phantom" if mode==SECRET else BOSS[area],294,166,20,YELLOW)
	label(["No brakes on the beach","Premium fuel only","Born to burn"][tour_city()] if mode==TOUR else TRICKS[titan] if mode==ARENA else "No plates. No mercy." if mode==SECRET else TAGLINES[area],294,193,12,WHITE)
	draw_set_transform(Vector2.ZERO)

func draw_wrecks():
	for wreck in wrecks:
		var t = wreck.life
		if t<0: continue
		var k = wreck.variant if wreck.variant>=0 else wreck.kind
		var sheet = RIVALS if wreck.variant>=0 else CARS
		var custom = wreck.get("rig",-1)>=0
		if custom:
			sheet = RIG_ART
			k = wreck.rig
		var pos = wreck.pos
		var scale_fx = (.72+.00215*(pos.y-80))*(1.64 if k>=10 else 1.0)
		if mode==TOUR and wreck.variant<0:
			sheet = IMPORTS
			k+=16*tour_city()
		var side = wreck.sign
		if not p.lite and (effects.size()<=40 or wreck==wrecks.front()): debris(pos,t,side,scale_fx)
		var hop = minf(t/.64,1)
		var travel = side*36*hop
		var at = pos+Vector2(travel,10*hop-190*hop*(1-hop))
		var fade = clampf((1.3-t)*2.4,0,1)
		if t<.64 and not p.lite:
			draw_set_transform(at,side*PI*hop)
			sprite(sheet,k,64 if custom else 48,56 if custom else 40,Vector2.ZERO,scale_fx,Color(.7,.55,.55))
			draw_set_transform(pos+Vector2(-side*91*t,290*t*t-185*t),t*13)
			sprite(BONNET,k%5,26,18,Vector2.ZERO,scale_fx)
			draw_set_transform(Vector2.ZERO)
		else:
			draw_set_transform(at,PI)
			sprite(sheet,k,64 if custom else 48,56 if custom else 40,Vector2.ZERO,scale_fx,Color(.32,.22,.3,fade))
			draw_set_transform(Vector2.ZERO)
			sprite(FIRE,int(t*15)%4,24,32,at-Vector2(0,16),scale_fx*1.25,Color(1,1,1,fade))

const TRICKS = ["Drops fuel tankers","Devours escorts","Revives wrecks","Swerves and splits"]

func arena_menu():
	heading("Maximum Carnage")
	label("Win each duel for +100 coins on the first clear",320,79,12,ICE,true)
	for i in 4:
		var x = 15+154*i
		var locked = i==3 and (p.crowns & 7)!=7
		box(x,99,147,111,Color("241943"))
		box(x,99,147,2,YELLOW if p.crowns & (1<<i) else PINK)
		var at = Vector2(x+73,154+sin(clock*3+i)*2)
		sprite(RIG_ART,i,64,56,at,1.68,Color.BLACK if locked else WHITE)
		label("Secret" if locked else TITANS[i],x+73,226,11,WHITE,true)
		label("Win all three" if locked else TRICKS[i],x+73,244,10,ICE,true)
		button("titan"+str(i),"Locked" if locked else "Rematch" if p.crowns & (1<<i) else "Fight",x,254,147,34)
	label("Best %08d"%p.arena_best,95,326,11,YELLOW,true)
	button("menu","Back",212,304,216,38)
	label("Hit >> to drop bridges",533,326,10,ICE,true)

func flyovers():
	for span in spans:
		var side = span.side
		var t = 0.0 if span.fall<0 else clampf((age-span.fall)/.45,0,1)
		var at = span.pos+Vector2(-side*87*t,36*t*t)
		if not span.landed:
			draw_set_transform(at,side*t*1.3,Vector2(-side,1))
			sprite(SPAN,0,112,36,Vector2.ZERO)
			draw_set_transform(Vector2.ZERO)
			if span.fall<0:
				draw_arc(span.pos,19,clock*2,clock*2+4,18,YELLOW,2)
		else:
			for j in 6:
				var chunk = span.pos+Vector2(-side*(j*9-29),16+sin(j*4)*5)
				draw_set_transform(chunk,j*2.8)
				draw_texture_rect_region(SPAN,Rect2(-9,-6,18,12),Rect2(j*18,11,18,12))
			draw_set_transform(Vector2.ZERO)
			if not p.lite and age-span.fall<1.1:
				debris(at,age-span.fall-.45,side,1.5)

func play_highlight():
	var live = reel.snapshot(self,false)
	var index = int(page_age*reel.RATE*.5)%reel.clip.size()
	reel.display(self,reel.clip[index])
	freeway()
	reel.display(self,live)
	box(0,0,640,38,INK)
	label("Instant replay   /   0.5x",20,24,14,YELLOW)
	label(reel.caption,495,24,13,ICE,true)
	box(0,289,640,71,INK)
	box(0,289,640.0*(index+1)/reel.clip.size(),3,PINK)
	button("leave_clip","Back",210,304,220,39)

func dial(index):
	dial_entry+=["N","O","S"][index]
	cheat_message = dial_entry
	if dial_entry.length()<3: return
	match dial_entry:
		"NOS":
			disco = not disco
			cheat_message = "Neon parade / "+("On" if disco else "Off")
		"SON":
			moon = not moon
			cheat_message = "Moon gravity / "+("On" if moon else "Off")
		_: cheat_message = "Try the name of our favourite AI..."
	if dial_entry in ["NOS","SON"]: sound.fx(9)
	dial_entry = ""

func defeat():
	var t = 1.0 if p.lite else clampf(page_age/1.25,0,1)
	for side in [-1,1]:
		var x = 320+side*(224+112*pow(1-t,3))
		sprite(REACTIONS if side<0 else CAST,0 if side<0 else 2,128,104,Vector2(x,147),1.12)
		var at = Vector2(x-side*65*(1-t),217-22*sin(t*PI))
		if not p.lite and t<.82:
			sprite(BLAST,mini(8,int(t*11)),64,64,at,1.18)
		draw_set_transform(at,side*t*PI)
		sprite(CARS,7,48,40,Vector2.ZERO,1.38,Color(1,1-t*.6,1-t*.6))
		draw_set_transform(Vector2.ZERO)
		if not p.lite and t>.7: sprite(FIRE,int(clock*9)%4,24,32,at-Vector2(0,21),1.0)
	ribbon("D   /   Tow truck en route",320,231,11,PINK)

func run_report():
	heading("Run stats")
	var grade = "In play" if card.origin=="pause" else card.grade(card.origin!="lost")
	label("%s    /    Wave %02d    /    %s"%[MODES[mode],wave,grade],320,89,14,YELLOW,true)
	var current = card.current()
	var rows = [["Clears",card.clears],["Time",stopwatch(card.seconds)],["Wrecks",card.kills],
		["Bosses",card.bosses],["Best combo",card.peak],["Deliveries",card.shots+card.assists],
		["Bullseyes",card.precision],["Escapes",card.misses],["Civilian hits",card.civilians],["Score",score]]
	for i in rows.size():
		var x = 30+295*(i/5)
		var y = 102+26*(i%5)
		box(x,y,284,24,Color("241747") if i%5%2 else Color("171039"))
		label(rows[i][0],x+11,y+17,12,WHITE)
		label(str(rows[i][1]),x+210,y+17,12,ICE,true)
	label("This wave    /    %d wrecks    /    %d bullseyes    /    %d escapes"%[current.kills,current.precision,current.misses],320,254,11,WHITE,true)
	label("S+   /   Clear with 3 bullseyes, no escapes or civilian hits",320,278,10,YELLOW,true)
	button("return_card","Back",209,302,222,39)
