extends RefCounted

const TRACKS = ["Sunset Strip","Midnight Mile","Hell Run"]
const LENGTH = [1200,1280,1350]
const RANKS = ["Rookie","Wheelman","Ace","Legend"]
const SKILLS = ["Tin / Stock","Michelle / Shield","Junior / Nitro"]
const GOALS = ["Finish two sprints","Ram eight rivals","Pass 30 cars"]
const QUOTAS = [2,8,30]
var track = 0
var origin = "showroom"
var derby = false
var lane = 1.5
var destination = 1.5
var pad = 0.0
var pad_id = -1
var finger = -1
var distance = 0.0
var elapsed = 0.0
var countdown = 0.0
var speed = 0.0
var boost = 0.0
var fuel = 0.0
var health = 3
var immunity = 0.0
var incoming = 0.0
var traffic = []
var passed = 0
var rams = 0
var wrecks = []
var reward = 0
var won = false
var new_best = false
var settled = false
var message = ""
var timer = 0.0
var row = 0
var rng = RandomNumberGenerator.new()

static func rank(p):
	return int(p.xp>=100)+int(p.xp>=300)+int(p.xp>=750)

static func today():
	return int(Time.get_unix_time_from_system()/86400)

static func weekly(p,day):
	var week = (day+3)/7
	if week>p.contract:
		p.contract = week
		p.progress = 0
		p.paid = false

static func collect(p,profile,day):
	if day<=p.gift: return false
	p.gift = day
	profile.earn(50)
	profile.save()
	return true

func reset(p,arena):
	derby = arena
	lane = 1.5
	destination = lane
	pad = 0
	finger = -1
	health = 4 if p.driver==1 else 3
	elapsed = 0.0
	countdown = 2.1
	distance = 0
	speed = 0
	boost = 0
	fuel = 100
	immunity = 0
	incoming = .25
	traffic.clear()
	wrecks.clear()
	row = 0
	passed = 0
	rams = 0
	reward = 0
	won = false
	new_best = false
	settled = false
	timer = 0
	rng.seed = 3017+track
	if derby: rng.randomize()

func announce(text):
	message = text
	timer = 1.05

func nitro(g):
	if countdown>0 or boost>0 or fuel<50 or settled: return
	boost = 1.45
	fuel-=50
	g.sound.fx(14)
	announce("Ram ready!")

func spawn_row():
	# At least two clear lanes, and no objects behind an obstacle in the same row.
	var first = rng.randi_range(0,3)
	var pair = (row%3==2 and track>0) or (derby and row%2==1)
	for i in (2 if pair else 1):
		traffic.append({"lane":(first+2*i)%4,"z":0.0,"kind":rng.randi_range(0,9)})
	if row%3==0:
		traffic.append({"lane":(first+1)%4,"z":0.0,"kind":-1})
	row+=1

func settle(g,finish):
	if settled: return
	settled = true
	won = finish
	var p = g.p
	var profile = g.profile
	var ms = roundi(elapsed*1000)
	if derby:
		new_best = ms>p.derby_ms
		p.derby_ms = maxi(ms,p.derby_ms)
		if elapsed>=30: profile.award(12)
	elif won:
		new_best = p.laps[track]==0 or ms<p.laps[track]
		if new_best: p.laps[track] = ms
		p.ribbons |= 1<<track
		profile.award(11)
		if p.ribbons==7: profile.award(13)
	reward = mini(180,passed+5*rams)+(60 if won else 0)
	p.xp+=mini(150,passed*2+6*rams)+(50 if won else 0)
	profile.earn(reward)
	weekly(p,today())
	var task = p.contract%3
	p.progress = mini(QUOTAS[task],p.progress+[int(won),rams,passed][task])
	g.sound.fx(9 if won or new_best else 12)
	g.change("podium")

func tick(g,dt):
	if settled: return
	countdown = maxf(0,countdown-dt)
	if countdown>0: return
	elapsed+=dt
	timer-=dt
	immunity-=dt
	boost = maxf(0,boost-dt)
	if boost<=0: fuel = minf(100,fuel+dt*(10 if g.p.driver==2 else 7))
	var axis = int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var steer = clampf(axis+pad,-1,1)
	if absf(steer)>.14: destination = clampf(lane+dt*steer*4.7,0,3)
	lane = move_toward(lane,destination,dt*6)
	if elapsed<.3 and elapsed>=dt and elapsed-dt<.001: g.sound.fx(10,1.08)
	if fmod(elapsed,4.2)<dt and elapsed>1: g.sound.fx(27 if derby else 10,.76+speed*.008)
	var cruise = 39+minf(16,elapsed*.36) if derby else 39
	speed = move_toward(speed,68 if boost>0 else cruise,dt*(65 if boost>0 else 31))
	distance+=speed*dt
	incoming-=dt
	if incoming<=0:
		spawn_row()
		incoming = maxf(.52,1.15-elapsed*.012) if derby else 1.28-track*.18
	for fx in wrecks.duplicate():
		fx.life+=dt
		if fx.life>.54: wrecks.erase(fx)
	for car in traffic.duplicate():
		car.z+=dt*(.24+speed*.010)
		if car.z>=.89 and car.z<=1.1 and absf(lane-car.lane)<.59:
			traffic.erase(car)
			if car.kind<0:
				fuel = minf(100,fuel+40)
				g.sound.fx(9,1.23)
				announce("Nitro +40")
			elif boost>0:
				rams+=1
				wrecks.append({"lane":car.lane,"life":0.0})
				g.sound.fx(8)
				announce("Smash! +5")
			elif immunity<=0:
				health-=1
				immunity = 1.2
				speed = 12
				g.sound.fx(12)
				announce("Impact!")
				if health<=0:
					settle(g,false)
					return
		elif car.z>1.12:
			traffic.erase(car)
			if car.kind>=0: passed+=1
	if not derby and (elapsed>=32 or distance>=LENGTH[track]):
		settle(g,distance>=LENGTH[track])

func center(z):
	return 320+sin(distance*.005+track)*94*(1-z)*(1-z)

func project(column,z):
	return Vector2(center(z)+(column-1.5)*(20+110*z*z),99+151*z*z)
