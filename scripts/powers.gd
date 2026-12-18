extends RefCounted

const NAMES = ["Magnetic Maggie","Black Hole Barry","Disco Dave","Electric Eddie","Ice Ice Baby","Rambo Junior"]
const HELP = ["Pulls rivals into one delayed blast","Swirls nearby rivals into a vortex","Makes rivals dance and lose speed","Arcs between nearby enemy cars","Freezes cars and leaves slick ice","Fires a salvo of homing rockets"]
const COLORS = [Color("ff4980"),Color("bf79ff"),Color("ff84ce"),Color("ffe758"),Color("56faff"),Color("8cff5c")]
const PERKS = ["Rapid fire","Wider blasts","Quick throws","Power surge"]
var perk = [0,0,0,0]
var minute = 0
var incoming = 0.0
var last_boss = 0

func reset():
	perk.fill(0)
	minute = 0
	incoming = .5
	last_boss = 0

func survival(g):
	var seconds = int(g.age)
	if seconds>g.p.survival_time:
		g.p.survival_time = seconds
		g.dirty = true
		if seconds in [60,180]: g.notify_unlock("Midnight suits / Baby Lab")
	if seconds>=(minute+1)*60:
		minute+=1
		var choice = randi_range(0,3)
		perk[choice]+=1
		g.announce("Minute %d / "%minute+PERKS[choice])
		g.sound.fx(9)
		for i in range(1,7): g.stock[i] = mini(g.stock[i]+2,g.capacity(i))
		if minute%3==0: g.stock[7] = 1
	if seconds>=180*(last_boss+1) and g.boss_car==null:
		g.area = last_boss%5
		g.spawn(10+g.area,2)
		last_boss+=1
	if g.age>=incoming:
		g.wave = 1+seconds/30
		var kind = randi_range(0,mini(9,2+g.wave))
		g.spawn(kind)
		incoming = g.age+maxf(.47,1.55-g.age*.0032)*(1.6 if g.boss_car else 1.0)

func targets(g,center,reach,excluded):
	var found = null
	for car in g.cars:
		if not g.hostile(car) or car in excluded: continue
		var dist = car.pos.distance_to(center)
		if dist<=reach:
			reach = dist
			found = car
	return found

func deploy(g,pos,id):
	var tier = g.p.lab_up[id-9]
	var reach = g.radius(id)
	var duration = [.44,1.25,2.6,.35,3.2,.48][id-9]
	if id in [11,13]: duration+=tier*.45
	var field = {"id":id,"pos":pos,"reach":reach,"life":0.0,"duration":duration,"links":[]}
	g.fields.append(field)
	if id in [9,10]: return
	if id in [11,13]:
		g.explode(pos,id)
		return
	g.burst(pos,18,id)
	var seen = []
	var at = pos
	for n in (3+tier):
		var target = targets(g,at,reach,seen)
		if target==null: break
		seen.append(target)
		if id==12:
			field.links.append([at,target.pos])
			at = target.pos
			g.explode(at,0,false)
			if g.hp<=0: return
		else:
			g.shots.append({"from":pos,"end":target.pos,"lock":target,"life":0.0,
				"time":.24+.08*n,"id":0,"stick":null,"jumps":0})
	if seen.is_empty(): g.pop(pos,"No lock")

func tick(g,dt):
	for f in g.fields.duplicate():
		f.life+=dt
		if f.life>=f.duration:
			g.fields.erase(f)
			if f.id in [9,10]:
				g.impact(f.pos,f.id)
				if g.hp<=0: return
			continue
		if f.id not in [9,10,11,13]: continue
		for car in g.cars:
			if not g.hostile(car) or car.pos.distance_to(f.pos)>f.reach: continue
			var side = 1 if int(car.lane)%2==0 else -1
			if f.id in [9,10]:
				var delta = car.pos-f.pos
				var progress = minf(1,dt/maxf(.001,f.duration-f.life))
				if f.id==10: delta = delta.rotated(dt*6)
				var dest = f.pos+delta*(1-progress)
				car.y = clampf(dest.y,84,272)
				car.lane = clampf(2.5+(dest.x-320)/(41+.299*(car.y-78)),0,5)
				car.pos = Vector2(g.lane_x(car.lane,car.y),car.y)
				car.stun = maxf(car.stun,.11)
			elif f.id==11:
				car.dance = g.age+.25
				car.goal = clampf(car.lane+sin(g.age*12)*2,0,5)
			elif car.get("ice_until",0)<g.age:
				car.stun = 1.65+.3*g.p.lab_up[4]
				car.ice_until = g.age+f.duration
				car.goal = clampf(car.lane+side*1.5,0,5)
