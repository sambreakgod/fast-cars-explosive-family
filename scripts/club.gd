extends "res://scripts/show.gd"

const FLEET = preload("res://art/collection.png")
const CHOPPER = preload("res://art/chopper.png")
const LIGHT = preload("res://art/light.png")
const MODELS = ["Boy Racer","Rice Rocket","Muscle Head","Drifter","NOSferatu","Sleeper","Family Wagon","Hot Rod Horror","Chrome Dome","Street King"]
const DELIVERY = ["Unlimited precision shots","Split across adjacent lanes","Heavy damage in a wide area","Sticks, then starts a chain","Fastest shot on the freeway","Stuns enemies for 3.5 sec","Bounces to nearby rivals","Clears traffic, spares civilians"]
var exhibit = 0
var preview = 0
var exhibit_from = "garage"

func halo(pos,scale_fx,color):
	if p.lights and not p.lite: sprite(LIGHT,0,96,96,pos,scale_fx,color)

func club():
	heading("Family business")
	button("rush","Boss Rush",38,82,267,41)
	button("weekly","Weekly",335,82,267,41)
	label("Five bosses   /   One run",172,146,12,WHITE,true)
	label("Hit !! to counter",172,166,12,ICE,true)
	label("Best %08d"%p.rush_best,172,190,12,YELLOW,true)
	label(WEEK_TASKS[p.week%3],468,146,12,WHITE,true)
	label("Complete" if p.weekly_won else "+150 coins   /   Mon UTC",468,166,12,ICE,true)
	label("Best %08d"%p.weekly_best,468,190,12,YELLOW,true)
	button("missions","Missions",38,213,267,39)
	button("collection","Collection",335,213,267,39)
	button("weapons","Ammo guide",38,261,267,39)
	button("train","Practice",335,261,267,39)
	button("challenges","Back",207,310,226,35)

func missions():
	heading("Missions")
	label("Each mission pays 75 coins once",320,89,12,ICE,true)
	for i in 4:
		var y = 104+i*49
		var count = mini(task_count(i),GOALS[i])
		label(TASKS[i],51,y+17,13,WHITE)
		label("%d / %d"%[count,GOALS[i]],365,y+17,12,YELLOW,true)
		box(51,y+27,352,5,GREY)
		box(51,y+27,352.0*count/GOALS[i],5,ICE)
		button("claim"+str(i),"Paid" if p.tasks & (1<<i) else "Claim" if count==GOALS[i] else "Locked",430,y,151,36)
	button("club","Back",210,308,220,36)

func collection():
	var found = p.cars & (1<<exhibit)
	var city = exhibit-10 if exhibit>=10 else exhibit%5
	draw_texture_rect_region(CITY,Rect2(0,0,640,180),Rect2(city*680+20,0,640,180))
	box(0,0,640,54,INK)
	box(0,171,640,189,INK)
	label("Trophy garage",24,34,20,YELLOW)
	label("%02d / 15 found"%task_count(2),609-90,33,13,ICE,true)
	if not p.lite:
		for i in 9:
			var y = 175+i*i
			box(0,y,640,1,Color("442952"))
			draw_line(Vector2(i*89-38,172),Vector2(i*133-218,248),Color("442952"))
	if found:
		halo(Vector2(320,150),4.4,Color(PINK,.64))
		if exhibit>=10:
			sprite(CAST,2,128,104,Vector2(510,109),1.25)
			sprite(RIGS,exhibit-5,72,48,Vector2(109,130),2.3)
			sprite(CARS,exhibit,48,40,Vector2(109,130),2.3)
		box(155,208,330,3,ICE)
	var name_ = MODELS[exhibit] if exhibit<10 else BOSS[city]
	sprite(FLEET,exhibit,128,56,Vector2(320,147+round(sin(clock*4))),2.85,Color.WHITE if found else Color("191532"))
	label("%02d   /   "%(exhibit+1)+name_,320,255,18,YELLOW,true)
	label(("Boss print   /   "+AREAS[city] if exhibit>=10 else "In your collection") if found else "Destroy this rival to unlock its artwork",320,277,11,ICE,true)
	button("prev","Previous",35,302,169,40)
	button("forward","Next",220,302,200,40)
	button(exhibit_from,"Back",436,302,169,40)

func weapons():
	heading("Delivery guide")
	for i in 8:
		var x = 32+i*73
		buttons.append([Rect2(x,76,66,54),"demo"+str(i)])
		box(x,76,66,54,Color("392153"))
		box(x,126,66,4,YELLOW if i==cursor else ICE if i==preview else GREY)
		sprite(ACTIONS,i+int(clock*6)%4*8,16,16,Vector2(x+33,101),2.35)
	label(AMMO[preview],320,159,17,YELLOW,true)
	label(DELIVERY[preview],320,182,13,WHITE,true)
	var t = fmod(page_age,1.85)
	var flight = .28 if preview==4 else .82
	var land = Vector2(419,256)
	for side in ([-1,1] if preview==1 else [0]):
		var goal = land+Vector2(side*57,0)
		var u = minf(t/flight,1.0)
		var at = Vector2(122,260).lerp(goal,u)-Vector2(0,sin(u*PI)*45)
		sprite(CARS,1,48,40,goal,1.15)
		if preview==6:
			sprite(CARS,3,48,40,goal+Vector2(88,0),1.15)
			if t>flight:
				var b = minf((t-flight)*2.5,1)
				at+=Vector2(88*b,-39*sin(PI*b))
		var delay = flight+(.54 if preview==3 else .4 if preview==6 else 0.0)
		if t<delay: sprite(ACTIONS,preview+int(clock*8)%4*8,16,16,at,1.6)
		elif preview==5:
			draw_arc(goal,20+30*(t-delay),0,TAU,32,ICE,3)
			label("ZZZ",419,228,14,ICE,true)
		elif t-delay<.6:
			sprite(BLAST,int((t-delay)*14),64,64,at,2 if preview in [2,7] else 1)
	button("club","Back",210,305,220,39)

func controls():
	heading("Touch and display")
	button("large","Large targets   "+("On" if p.large else "Off"),110,85,420,42)
	button("sensitivity","Drag speed   "+["Slow","Normal","Fast"][p.sensitivity],110,138,420,42)
	button("lights","Dynamic lighting   "+("On" if p.lights else "Off"),110,191,420,42)
	button("markers","Shape cues  "+("On" if p.markers else "Off"),68,244,245,40)
	button("guard","Touch guard  "+("On" if p.guard else "Off"),322,244,250,40)
	button("settings","Back",210,302,220,40)

func sky_traffic():
	if p.lite: return
	var pos = Vector2(fmod(age*36+175*area,850)-92,61+sin(age*2)*5)
	if p.lights:
		var x = pos.x+sin(age)*38
		draw_colored_polygon([pos+Vector2(9,6),Vector2(x-18,123),Vector2(x+18,123)],Color(ICE,.09))
	sprite(CHOPPER,int(age*17)%4,56,24,pos,.8)
	for side in [-1,1]:
		var x = 320+side*(235+fmod(age*60,140))
		sprite(FLEET,(area*2+int(age/2))%10,128,56,Vector2(x,124),.25)

func practice_hud():
	ribbon("%d/3  "%(lesson+1)+practice_message,320,60,13,YELLOW)
	if lesson==0 and not cars.is_empty():
		draw_arc(cars[0].pos,28+sin(clock*6)*3,0,TAU,24,YELLOW,2)
	elif lesson==1 and ammo==2:
		draw_arc(Vector2(320,166),12,0,TAU,16,YELLOW,3)
	else:
		var bounds = Rect2(128,307,56,45) if lesson==1 else Rect2(496,307,133,45)
		draw_rect(bounds.grow(2),YELLOW,false,2)
