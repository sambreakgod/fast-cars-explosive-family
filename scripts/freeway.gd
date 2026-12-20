extends Node2D

const AREAS = ["Los Angerless","London Drift","Tokyo Tyre Fire","Las Vengeance","The Information Superhighway"]
const MODES = ["Story","Endless","Rush Hour","Family Planning","Divorce Mode","Daily","Boss Rush","Weekly","Practice","Phantom","Pursuit","Co-op","Carnage","Survival","Range","World Tour","Rematch"]
const REMATCH = 16
const Circuit = preload("res://scripts/circuit.gd")
var beta = preload("res://scripts/beta.gd").new()
var race = Circuit.new()
var rematch = 0
var wild_event = -1
var event_rng = RandomNumberGenerator.new()
const TOUR = 15
const Scorecard = preload("res://scripts/scorecard.gd")
var card = Scorecard.new()
var opener = 0
var dial_entry = ""
var cheat_message = "Three letters. One overpowered exhaust."
var moon = false
var disco = false
const DESTINATIONS = ["Miami Vice Grip","Dubai or Die","Motor Hell"]
const KINGS = ["Hydro Planer","The Gold Standard","Infernal Combustion"]
const FORECAST = ["Flash flood","Sandstorm","Lava surge"]
const PANORAMA = preload("res://art/tour.png")
const TURNPIKE = preload("res://art/tour_road.png")
const IMPORTS = preload("res://art/tour_cars.png")
var cinema = false
var cinema_page = 0
var escort_sent = false
var rescued = 0
var ambush = false

func tour_city():
	return clampi((wave-1)/10,0,2)

func storm():
	return mode==TOUR and fmod(age,16.0)>=10

func tour_events():
	if not escort_sent and age>=9:
		escort_sent = true
		for lane in [1,4]:
			var van = spawn(CIV,lane)
			van.armor = 1
			van.speed = 19
		announce("Convoy / Protect both vans")
	if not ambush and age>=23:
		ambush = true
		var leader = spawn(2,2,88,1)
		leader.captain = true
		leader.hp = 5
		leader.maxhp = 5
		for lane in [0,5]: spawn([3,4,7][tour_city()],lane)
		announce("Ambush / Break the captain!")
		sound.fx(16)

const SURVIVAL = 13
const RANGE_MODE = 14
const Powers = preload("res://scripts/powers.gd")
var powers = Powers.new()
var fields = []
var real_profile = null
var specimen = 0
var boost_page = false

func loadout(slot):
	if slot in [0,7]: return slot
	var mask = 1<<(slot-1)
	if p.boost & mask: return slot+12
	return slot+8 if p.gear & mask else slot

func weapon(slot):
	if slot in [0,7] or mode in [TRAIN,DAILY,WEEKLY]: return slot
	if mode==RANGE_MODE: return slot+12 if boost_page and slot>=3 else slot+8
	return loadout(slot)

func ammo_name(slot):
	var id = weapon(slot)
	return Powers.NAMES[id-9] if id>=9 else AMMO[id]

func stopwatch(seconds):
	return "%02d:%02d"%[int(seconds)/60,int(seconds)%60]

func restore_player():
	if real_profile!=null:
		profile = real_profile
		p = profile.data
		real_profile = null
		notices.clear()
		dirty = false

const ARENA = 12
const TITANS = ["The Mothertrucker","Carzilla","The Undertaker","Karen in a Caravan"]
const RIG_ART = preload("res://art/carnage.png")
const SPAN = preload("res://art/flyover.png")
const Reel = preload("res://scripts/highlights.gd")
var reel = Reel.new()
var spans = []
var titan = 0
var graveyard = []

const PURSUIT = 10
const DUO = 11
var patrol = preload("res://scripts/patrol.gd").new()

func street():
	return mode in [PURSUIT,DUO]

const RUSH = 6
const WEEKLY = 7
const TRAIN = 8
const SECRET = 9
var slow_finish = 0.0
var last_hit = Vector2.ZERO
var stick = Vector2.ZERO
var pad_move = 0.0
var pad_device = -1
var trigger_down = false
var idle = 0.0
var boot = .72
const TASKS = ["Wreck 30 rivals","Land 20 bullseyes","Collect 8 cars","Beat all 5 bosses"]
const GOALS = [30,20,8,5]
const WEEK_TASKS = ["Protect all civilians","Stop every escape","Land 8 bullseyes"]
var lesson = 0
var victory = false
var practice_message = ""
var drag_origin = 0.0
var drag_start = 0.0
var impact_at = Vector2.ZERO
var hit_timer = 0.0
var rush_reply = 0.0
var rush_break = false

func task_count(index):
	if index==0: return p.kills
	if index==1: return p.perfect
	var count = 0
	for k in range(10 if index==3 else 0,15):
		if p.cars & (1<<k): count+=1
	return count

func claim_task(index):
	if (p.tasks & (1<<index)) or task_count(index)<GOALS[index]: return
	p.tasks |= 1<<index
	profile.earn(75)
	notify_unlock("Mission +75 coins")
	profile.save()

const DIFFICULTIES = ["Cruise","Arcade","Overdrive"]
const MEDALS = ["No medal","Bronze","Silver","Gold"]
const DAILY = 5
const RULES = ["Rapid fire","Turbo traffic","Wide blasts"]
const DRIVERS = ["Axel","Clutch"]

func challenge(rule):
	return mode==DAILY and p.daily_day%3==rule

func challenge_driver(car):
	var index = (p.duels+p.losses)%2
	car.driver = index
	var last = p.record[index]
	var line = ["My rear view is your future.","My warranty covers revenge.","Still adjusting your mirrors?"]
	var reply = ["Eat my carbon footprint!","That dent was personal.","Last time was too easy!"]
	quote = DRIVERS[index]+" > "+(line if index==0 else reply)[mini(2,last)]
	quote_time = 2.7

func record_duel(car,won):
	p.record[car.driver] = 1 if won else 2
	if won:
		p.duels+=1
		if p.duels==3: notify_unlock("Pit Bots / Career")
	else: p.losses+=1
	dirty = true
var roster = RandomNumberGenerator.new()
var chapter = 0
var panel = 0
const AMMO = ["Baby Boom","The Twins","Fat Freddie","Sticky Ricky","NOS Baby","Crying Colin","Bouncing Barry","Nuclear Nigel"]
const BOSS = ["Brian O'Chrome","Johnny Tran-sistor","The Rocker","Dom Torettoaster","NOS-2000"]
const UP = ["Cyborg arm","Fire rate","Blast radius","Shot speed","Ammo capacity","Family charge","City armour"]
const LINES = [
	["Special delivery!","You've just been fathered!","Who's your daddy?","Family first!","I live my life one nappy at a time!"],
	["Aim properly, you idiot!","Here come the twins!","I'm not doing this again!","You better be changing that one!","Nice shot! Did you mean to do that?","Try aiming at the ones with engines!"],
	["Humanity lacks sufficient horsepower.","Family detected. Initiating unnecessary monologue.","You cannot defeat my aftermarket exhaust.","Emissions regulations are for the weak.","I paid extra for those rims.","Recalculating my life choices."]]
const CIV = 15
const WALK = 16
var profile = preload("res://scripts/profile.gd").new()
@onready var sound = $Sound
var p
var mixer_from = "settings"
var screen = "menu"
var mode = 0
var wave = 1
var area = 0
var score = 0
var hp = 100
var combo = 0
var streak = 0
var streak_goal = 0
var streak_won = false
var precision_hits = 0
var near_misses = 0
var signs = []
var knockout = 0.0
var fallen = 0
var reaction = 0.0
var drag_offset = 0.0
var power = 0.0
var frenzy = 0.0
var clock = 0.0
var age = 0.0
var cooldown = 0.0
var aim = Vector2(320,180)
var touch = false
var held = -1
var dragging = -1
var tin = 320.0
var ammo = 0
var stock = []
var cars = []
var shots = []
var effects = []
var remaining = 0
var scheduled = 0
var next_spawn = 0.0
var next_civ = 0.0
var next_walk = 0.0
var boss_pending = false
var boss_lost = false
var ending = false
var clear_delay = 0.0
var escaped = false
var hurt = false
var bonus = 0
var flash = 0.0
var banner = ""
var banner_time = 0.0
var quote = ""
var quote_time = 0.0
var last_tin = 320.0
var walk_time = 0.0
var throw_time = 0.0
var combo_time = 0.0
var combo_text = ""
var boss_warning = ""
var boss_car = null
var impact_sound = 0.0
var replay = false
var wave_score = 0
var wave_coins = 0
var coins_gained = 0
var wave_kills = 0
var rating = 0
var page_age = 0.0
var notices = []
var notice_time = 0.0
var drops = []
var turbo = 0.0
var wrecks = []
var intro = 0.0
var intro_played = false
var dirty = false
var save_timer = 0.0

func _ready():
	profile.load_save()
	event_rng.randomize()
	profile.unlocked.connect(notify_unlock)
	p = profile.data
	sound.configure(p)
	Input.joy_connection_changed.connect(pad_connection)

func pad_connection(device,connected):
	if not connected and screen=="race" and device==race.pad_id: change("pit")
	if mode==DUO and device in [patrol.driver,patrol.gunner] and not connected:
		patrol.reset_inputs()
		if screen=="drive": change("pause")
	if not connected and device==pad_device:
		pad_device = -1
		stick = Vector2.ZERO
		pad_move = 0
		trigger_down = false
		if screen=="drive": change("pause")

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and screen=="race": change("pit")
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and screen == "drive":
		change("pause")
	if what == NOTIFICATION_WM_CLOSE_REQUEST and p != null:
		profile.save()

func change(page):
	beta.last_frame = 0
	if page=="pit":
		race.finger = -1
		race.pad = 0
	if page in ["menu","lab"]: restore_player()
	if page=="drive" and mode==DUO:
		patrol.seats(Input.get_connected_joypads())
		pad_move = 0
		stick = Vector2.ZERO
		trigger_down = false
	else: patrol.reset_inputs()
	screen = page
	idle = 0
	boot = 0
	page_age = 0
	if page!="drive": sound.radio.stop()
	held = -1
	dragging = -1
	profile.save()
	queue_redraw()

func comic(index,view_only=false):
	opener = 0
	cinema = view_only
	chapter = index
	panel = 0
	change("comic")

func refresh_daily():
	profile.rollover(int(Time.get_unix_time_from_system()/86400))

func level(i):
	if mode in [DAILY,WEEKLY,TRAIN]: return 0
	var n = p.up[i]
	var extra = 0
	if mode==SURVIVAL and i in [1,2,3,5]:
		extra = mini(8,powers.perk[[1,2,3,5].find(i)])
	return n * (1.0 - .08*(n-1))+extra

func max_hp():
	return 100+roundi(10*level(6))

func notify_unlock(title):
	notices.append(title)
	if notices.size()==1: notice_time = 2.3

func start(index,selected=0):
	if index==TOUR:
		if selected<0 or selected>mini(30,p.route): return
	elif selected<0 or selected>mini(50,p.best): return
	replay = index==0 and selected>0 and selected!=p.wave
	restore_player()
	mode = index
	if mode==RANGE_MODE:
		real_profile = profile
		profile = real_profile.get_script().new()
		profile.sandbox = true
		profile.data = p.duplicate(true)
		p = profile.data
	powers.reset()
	card = Scorecard.new()
	wave = (selected if selected else p.wave) if mode==0 else 1
	if mode==TOUR: wave = selected if selected else p.tour
	if mode==DAILY:
		refresh_daily()
		roster.seed = hash("Family"+str(p.daily_day))
		wave = 4+10*(p.daily_day%5)
	if mode==RUSH: wave = 5
	if mode==REMATCH: wave = 5+rematch*10
	if mode==SECRET: wave = 50
	if mode==ARENA: wave = 5+titan*10
	if mode==WEEKLY:
		profile.weekly_reset(int(Time.get_unix_time_from_system()/86400))
		wave = 6+10*(p.week%5)
		roster.seed = hash("Week"+str(p.week))
	hp = max_hp()
	score = 0
	power = 0
	combo = 0
	stock = [0,0,0,0,0,0,0,0]
	begin_wave()

func begin_wave():
	beta.reset_sample()
	card.begin()
	wild_event = event_rng.randi_range(0,2) if mode in [0,1] and wave>=4 and wave%5!=0 else -1
	change("drive")
	patrol.begin()
	fields.clear()
	reel = Reel.new()
	graveyard.clear()
	spans.clear()
	escort_sent = false
	rescued = 0
	ambush = false
	if mode in [0,1,PURSUIT,DUO,ARENA,TOUR] and (mode!=0 or wave>=4):
		for side in [-1,1]:
			spans.append({"side":side,"pos":Vector2(320+side*217,154),"fall":-1.0,"landed":false})
	area = [1,2,4][tour_city()] if mode==TOUR else ((wave-1)/10)%5
	cars.clear()
	knockout = 0.0
	slow_finish = 0.0
	victory = false
	rush_reply = 0
	rush_break = false
	hit_timer = 0
	reaction = 0.0
	precision_hits = 0
	near_misses = 0
	streak = 0
	streak_goal = 5+area*2
	streak_won = false
	signs.clear()
	for side in [-1,1]:
		for i in 3:
			signs.append({"pos":Vector2(320+side*(190+i*46),107+i*50),"broken":false})
	shots.clear()
	effects.clear()
	wrecks.clear()
	drops.clear()
	turbo = 0
	intro = 0
	intro_played = false
	wave_score = score
	wave_coins = p.coins
	wave_kills = p.kills
	age = 0
	flash = 0
	frenzy = 0
	cooldown = 0
	ammo = 0
	tin = 175 if mode==DUO else 320
	if mode==DUO: aim = Vector2(180,175)
	last_tin = tin
	throw_time = 0
	walk_time = 0
	combo_time = 0
	boss_car = null
	boss_warning = ""
	impact_sound = 0
	hurt = false
	escaped = false
	boss_lost = false
	ending = false
	clear_delay = 0.0
	boss_pending = wave%5==0
	# Teach the pattern with pairs before increasing lane pressure.
	scheduled = 21+mini(18,wave*2)+int(maxi(0,wave-9)*.45)
	if boss_pending:
		scheduled = int(scheduled*.55)
	if mode==DAILY:
		scheduled = 30+area*2
	elif mode==WEEKLY:
		scheduled = 32+area*2
	elif mode in [RUSH,SECRET,ARENA,REMATCH]:
		scheduled = 0
	else:
		scheduled = roundi(scheduled*[.80,1.0,1.20][p.difficulty])
	if mode==TOUR: scheduled = maxi(12,scheduled-5)
	if mode==0 and wave<=3: scheduled-=4-wave
	if street(): scheduled+=14 if mode==DUO else 4
	remaining = scheduled
	next_spawn = .4
	next_civ = 3
	next_walk = 12
	stock[0] = scheduled+5 if mode==3 else -1
	for i in range(1,8):
		var reward = [0,3,2,2,3,2,2,int(wave%5==0)][i]
		stock[i] = mini(stock[i]+reward,capacity(i))
	if mode in [SURVIVAL,RANGE_MODE]:
		next_spawn = INF
		remaining = 0
		if mode==RANGE_MODE:
			stock.fill(-1)
			ammo = specimen+1
			next_civ = INF
			next_walk = INF
			announce("Firing range / "+ammo_name(ammo))
		else: announce("Survival / No repairs")
		return
	if mode==TRAIN:
		stock = [-1,0,9,0,0,0,0,0]
		remaining = 0
		next_civ = INF
		next_walk = INF
		lesson = 0
		lesson_setup()
		return
	if mode in [RUSH,SECRET,ARENA,REMATCH]:
		next_civ = INF
		next_walk = INF
		age = 4.9
		announce(TITANS[titan] if mode==ARENA else "Phantom" if mode==SECRET else "Boss Rush")
	elif mode==TOUR: announce(DESTINATIONS[tour_city()]+" / %02d"%wave)
	elif street(): announce("Street Wars / "+MODES[mode])
	elif mode==DAILY: announce("Daily / "+RULES[p.daily_day%3])
	elif mode==WEEKLY: announce(WEEK_TASKS[p.week%3])
	else: announce("%s  /  Wave %02d" % [AREAS[area],wave])
	say(2,(wave-1)%4)

func lesson_setup():
	cars.clear()
	shots.clear()
	held = -1
	cooldown = 0
	banner_time = 0
	quote_time = 0
	ammo = 0
	stock[2] = 9
	if lesson==0:
		spawn(0,2,155)
		spawn(CIV,5,159)
	elif lesson==1:
		spawn(2,2,166)
		spawn(2,3,166)
		spawn(CIV,0,148)
	else:
		power = 100
	for c in cars: c.speed = 0
	practice_message = ["Tap or click red. Protect cyan SAFE.","Pick slot 3. Aim between trucks.","Tap Family or press Space!"][lesson]

func practice_impact(pos,id):
	var hit = 0
	for c in cars:
		if c.pos.distance_to(pos)>radius(id): continue
		if c.kind==CIV:
			stock[2] = 9
			practice_message = "Cyan is safe! Try again"
			return
		hit+=1
	if (lesson==0 and hit>0 and id==0) or (lesson==1 and hit==2 and id==2):
		lesson+=1
		lesson_setup()
		sound.fx(9)
	elif lesson==0: practice_message = "Pick 1 and hit the marked rival"
	else:
		stock[2] = 9
		practice_message = "Pick 3. Aim between trucks"

func capacity(i):
	return (1 if i==7 else 5)+roundi(level(4))

func announce(msg):
	banner = msg
	banner_time = 1.65

func say(who,index):
	quote = ["Tin","Michelle","NOS-2000"][who]+" > "+LINES[who][index]
	quote_time = sound.speak(who,index)

func multiplier():
	return 10 if combo>=20 else 5 if combo>=10 else 3 if combo>=6 else 2 if combo>=3 else 1

func best_score():
	if mode==TOUR: return p.tour_score
	if mode==SURVIVAL: return p.survival_best
	if mode==RANGE_MODE: return 0
	if mode==ARENA: return p.arena_best
	if street(): return p.street_best[mode-PURSUIT]
	if mode==SECRET: return p.phantom_best
	if mode==TRAIN: return 0
	if mode==WEEKLY: return p.weekly_best
	if mode==REMATCH: return p.duel_best
	if mode==RUSH: return p.rush_best
	return p.daily_best if mode==DAILY else p.scores[mode]

func points(n):
	score += n
	if mode in [TRAIN,RANGE_MODE]: return
	if mode==TOUR: p.tour_score = maxi(p.tour_score,score)
	elif mode==SURVIVAL: p.survival_best = maxi(score,p.survival_best)
	elif mode==ARENA: p.arena_best = maxi(score,p.arena_best)
	elif street(): p.street_best[mode-PURSUIT] = maxi(score,best_score())
	elif mode==SECRET: p.phantom_best = maxi(score,p.phantom_best)
	elif mode==REMATCH: p.duel_best = maxi(score,p.duel_best)
	elif mode==RUSH: p.rush_best = maxi(p.rush_best,score)
	elif mode==WEEKLY: p.weekly_best = maxi(p.weekly_best,score)
	elif mode==DAILY: p.daily_best = maxi(score,p.daily_best)
	else: p.scores[mode] = maxi(score,p.scores[mode])
	dirty = true

func activate():
	if power>=100 and frenzy<=0 and knockout<=0:
		power = 0
		frenzy = 8
		cooldown = 0
		announce("Family First!")
		say(0,3)
		if mode==TRAIN: change("trained")

func pick(i):
	if stock[i]!=0:
		ammo = i
		announce(ammo_name(i))
	else:
		announce("Empty!")

func release_point():
	return Vector2(tin+21,222)

func flight_time(dest):
	if weapon(ammo)==4: return .075
	return (.15+dest.distance_to(release_point())/1100)/(1+.17*level(3))

func arc_position(shot,t):
	if shot.stick!=null: return shot.end
	var height = clampf(shot.time*150,8,65)
	return shot.from.lerp(shot.end,t)-Vector2(0,4*height*t*(1-t))

func target():
	var pos = aim
	if touch and p.assist:
		var best = 42.0 if p.large else 32.0
		for c in cars:
			if hostile(c) and aim.distance_to(c.pos)<best:
				best = aim.distance_to(c.pos)
				# Project the selected lane forward for the duration of the throw.
				var dt = maxf(0,flight_time(c.pos)-maxf(0,c.stun))
				var velocity = c.speed*(.68+.0042*(c.y-80))*(.74 if frenzy>0 else 1.0)
				var travel = dt+1.25*clampf(c.boost,0,dt)
				var y = minf(275,c.y+velocity*travel*(1+.0021*c.speed*travel))
				var lane = move_toward(c.lane,c.goal,dt*(3 if c.boss or c.variant in [0,3] else 1.5))
				if c.get("reverse",0)>age:
					y = maxf(84,c.y-66*minf(dt,c.reverse-age))
					lane = c.lane
				pos = Vector2(lane_x(lane,y),y)
	if mode==4 and fmod(age,12)>9:
		pos.x += 26*sin(age*4)
	return pos.clamp(Vector2(8,80),Vector2(632,286))

# Predict the first impact only. Ricochets and delayed charges can move again.
func civilian_risk(dest,id,flight=-1.0):
	if id in [7,16,17]: return false
	var dt = flight_time(dest) if flight<0 else flight
	for c in cars:
		if c.kind<CIV: continue
		var future = c.pos+Vector2(dt*55,0)
		if c.kind==CIV:
			var y = c.y+dt*c.speed*(.68+.0042*(c.y-80))*(1+.0021*c.speed*dt)
			if y>=277: continue
			future = Vector2(lane_x(c.lane,y),y)
		if id==1:
			var gap = Vector2(22+.1*(dest.y-80),0)
			if minf(future.distance_to(dest-gap),future.distance_to(dest+gap))<=radius(id): return true
		elif future.distance_to(dest)<=radius(id)+3: return true
	return false

func fire():
	if (mode==TRAIN and lesson==2) or knockout>0 or intro>0 or ending or cooldown>0 or stock[ammo]==0:
		return
	var origin = release_point()
	var dest = target()
	var flight = flight_time(dest)
	if touch and p.guard and mode!=TRAIN and civilian_risk(dest,weapon(ammo),flight):
		# Optional safety lock. Do not consume stock or start a cooldown.
		return
	card.shots+=1
	throw_time = .31
	for side in ([-1,1] if weapon(ammo)==1 else [0]):
		var end = dest+Vector2(side*(22+.1*(dest.y-80)),0)
		shots.append({"from":origin,"end":end,"life":0.0,"time":flight,"id":weapon(ammo),"stick":null,"jumps":3 if weapon(ammo)==6 else 0})
	var id = weapon(ammo)
	if id>=9 and id<=14 and mode!=RANGE_MODE and p.lab_used!=63:
		p.lab_used |= 1<<(id-9)
		dirty = true
		if p.lab_used==63: profile.award(9)
	sound.fx(id+8 if id>=9 else id)
	if id==1:
		say(1,1)
	elif quote_time<=0 and randf()<.085:
		say(0,[0,1,2,4].pick_random())
	if stock[ammo]>0:
		stock[ammo]-=1
	if mode!=RANGE_MODE: ammo = 0
	cooldown = .8/(1+.15*level(1))*(.5 if frenzy>0 else .6 if turbo>0 or challenge(0) else 1.0)

func radius(i):
	if i>=9:
		return ([100,116,84,119,78,161,148,88,104,58][i-9]+8*p.lab_up[Powers.tier_index(i)])*(1.2 if frenzy>0 else 1.0)
	return [36,32,76,53,32,72,37,900][i]*(1+.085*level(2))*(1.35 if frenzy>0 else 1.25 if challenge(2) else 1.0)

func hostile(c):
	return c.kind<CIV and not (c.kind==5 and c.y<144)

func lane_x(lane,y):
	return 320+(lane-2.5)*(41+.299*(y-78))

func safe_entry(first,y):
	for offset in 6:
		var lane = (first+offset)%6
		var pos = Vector2(lane_x(lane,y),y)
		if offset and cars.any(func(c): return absf(c.lane-lane)<.6 and absf(c.y-y)<35): continue
		var danger = false
		for shot in shots:
			if shot.id in [7,16,17]: continue
			if shot.end.distance_to(pos)<radius(shot.id)+20:
				danger = true
				break
		if not danger: return lane
	return first

func spawn(kind,lane=-1,y=84.0,variant=-1):
	if lane<0:
		lane = randi_range(0,5)
		for attempt in 6:
			if not cars.any(func(other): return abs(other.lane-lane)<.6 and abs(other.y-y)<35):
				break
			lane = (lane+1)%6
		# Prefer open lanes outside the footprint of shots already in flight.
		if kind==CIV and not shots.is_empty():
			lane = safe_entry(lane,y)
	var life = [1,1,3,1,1,1,2,1,2,3,10,12,19,15,22,1,1][kind]
	var boss = kind>=10 and kind<CIV
	if boss and wave%10==0:
		life+=4
	if variant>=0: life = [1,3,3,1,2,32][variant]
	var c = {"variant":variant,"kind":kind,"lane":float(lane),"goal":float(lane),"y":y,"pos":Vector2(lane_x(lane,y),y),
		"hp":life,"maxhp":life,"speed":randf_range(22,28)+minf(16,wave*.4),"time":0.0,
		"boss":boss,"stun":0.0,"shield":false,"warn":0.0,"action":3.0,"boost":0.0,"hit":0.0,"phase":0,"attack":0,"shield_time":0.0,"turns":0,"morph":0.0}
	if kind==WALK:
		c.pos = Vector2(-5,y)
	elif boss:
		c.speed = 5.6 if kind==12 or kind==14 else 7.3
		boss_car = c
		if mode==ARENA:
			c.hp = [19,23,16,20][titan]
			c.maxhp = c.hp
			c.speed = [6.4,5.1,6.8,6.2][titan]
			c.rig = titan
			spawn(0,0,99)
			spawn(0,5,99)
		if mode==TOUR:
			quote = KINGS[tour_city()]+" > "+["I brake for no buoy.","I run on liquid assets.","Try my heated seats."][tour_city()]
			quote_time = 3.5
		announce(KINGS[tour_city()] if mode==TOUR else TITANS[titan] if mode==ARENA else "Phantom" if variant==5 else "Boss  /  "+BOSS[kind-10])
		if mode!=TOUR: say(2,1)
		if mode==REMATCH:
			c.hp+=6
			c.maxhp = c.hp
			c.action = 2.2
			c.speed*=1.12
		if mode==RUSH:
			c.action = 2.6
			quote = BOSS[area]+" > "+["Catch me!","Meet my crew.","Steel beats nappies.","Family convoy!","I own this road."][area]
			quote_time = 2.3
			rush_reply = 2.3
			sound.radio.stop()
	elif kind==7:
		c.speed*=1.55
	elif kind==2:
		c.speed*=.75
	if variant==2: c.speed*=.82
	if mode not in [DAILY,WEEKLY]: c.speed*=[.87,1.0,1.09][p.difficulty]
	cars.append(c)
	if kind<WALK:
		sound.fx(27 if boss or kind in [2,7,9] else 10,randf_range(.89,1.11))
	return c

func traffic(dt):
	if remaining>0 and age>=next_spawn:
		var kind = randi_range(0,mini([5,6,7,8,9][area],1+int(wave/2)))
		if area==2 and randf()<.35: kind = 3
		if area==3 and randf()<.35: kind = [2,7].pick_random()
		var order = scheduled-remaining
		if wave<=3 and order<4:
			kind = 0 if order<3 else 1
		var variant = -1
		var lane_id = -1
		if mode in [DAILY,WEEKLY]:
			kind = roster.randi_range(0,5+area)
			lane_id = roster.randi_range(0,5)
		if wave>=3 and order%7==4:
			var unlocked = 1+int(wave>=6)+int(wave>=11)+int(wave>=16)
			var offset = p.daily_day if mode==DAILY else wave
			variant = (offset+order/7)%unlocked
			kind = [0,2,2,0][variant]
		if (mode in [0,1,TOUR] and wave>=4 and order==9 and wave%3==1) or (street() and order in [6,7,17,18]):
			variant = 4
			kind = 2
		var wanted = street() and age>=patrol.next_chase
		if wanted:
			kind = 4
			variant = -1
			patrol.next_chase = age+8
		var lead = spawn(kind,lane_id,84.0,variant)
		if wanted:
			lead.wanted = true
			challenge_driver(lead)
			lead.hp = 2
			lead.maxhp = 2
			lead.speed*=1.15
			sound.fx(16)
		if mode in [DAILY,WEEKLY]: lead.speed = (24+area*3)*(1.32 if challenge(1) else 1.0)
		remaining-=1
		# A side-by-side pair creates a deliberate two-car shot. Keep the last spawn on schedule.
		if mode not in [DAILY,WEEKLY] and remaining>=2 and order%(6 if wave<4 else 5)==1:
			var side = 1 if lead.lane<3 else -1
			var lane = int(lead.lane)+side
			if not cars.any(func(c):return c.lane==lane and c.y<115):
				spawn(0,lane)
				remaining-=1
		next_spawn = .4+46.5*(scheduled-remaining)/scheduled
	if boss_pending and intro_played and age>=5.0:
		boss_pending = false
		spawn(10+area,2,84.0,5 if mode==SECRET else -1)
	if not ending and age>=next_civ:
		spawn(CIV, int(next_civ*7+(p.week if mode==WEEKLY else p.daily_day))%6 if mode in [DAILY,WEEKLY] else -1)
		next_civ+=5.5 if mode in [DAILY,WEEKLY] else randf_range(4,7)*(.4 if mode==2 else 1.3 if wave<=2 else 1.0)
	if not ending and age>=next_walk:
		spawn(WALK,0,[227,282].pick_random())
		next_walk+=18
	for c in cars.duplicate():
		c.hit-=dt
		if c.kind==WALK:
			c.pos.x+=dt*55
			if c.pos.x>650: cars.erase(c)
			continue
		c.stun-=dt
		if c.get("reverse",0)>age:
			c.y = maxf(84,c.y-dt*66)
			c.pos = Vector2(lane_x(c.lane,c.y),c.y)
			continue
		if c.stun>0: continue
		c.time+=dt
		c.boost-=dt
		c.shield_time-=dt
		c.morph-=dt
		c.shield = (c.kind==8 and fmod(c.time,3)<1.3) or c.shield_time>0
		match c.variant:
			0: # Intercept the lane directly below Tin.
				if fmod(c.time,2.4)<dt:
					c.goal = clampf(round((tin-320)/90.0+2.5),0,5)
					c.boost = .52
			1: # Monster truck winds up, then charges.
				if fmod(c.time,3.2)<dt: c.boost = 1.1
			2: c.shield = fmod(c.time,3.6)<1.55
			3: c.goal = 2.5+2.5*sin(c.time*1.6)
		if c.kind in [1,9] and abs(c.goal-c.lane)<.01 and randf()<dt*1.35:
			c.goal = clampf(c.goal+[-1,1].pick_random(),0,5)
		if c.kind==3:
			c.goal = clampf(c.goal+sin(c.time*3.7)*dt*3,0,5)
		if c.kind==5 and c.y<144 and c.y+dt*50>=144 and not c.phase:
			c.phase = 1
			sound.fx(14)
		if c.kind in [4,9] and fmod(c.time,3.0)<dt:
			c.boost = .85
			sound.fx(14)
		if c.kind==6 and c.time>=3 and c.phase==0:
			c.phase = 1
			spawn(0,(int(c.lane)+1)%6,c.y-12)
		if storm() and hostile(c) and not c.boss:
			match tour_city():
				0: c.goal = clampf(c.goal+sin(age*2+c.lane)*dt*1.6,0,5)
				1: c.goal = minf(5,c.goal+dt*.82)
				2: c.boost = maxf(c.boost,.12) if fmod(age,2)<.42 else c.boost
		if c.boss:
			boss_move(c,dt)
		c.lane = move_toward(c.lane,c.goal,dt*(3 if c.boss or c.variant in [0,3] else 1.5))
		c.y+=dt*c.speed*(.28 if c.get("dance",0)>age else 1.0)*(2.25 if c.boost>0 else 1.0)*(.74 if frenzy>0 and hostile(c) else 1.0)*(.68+.0042*(c.y-80))
		c.pos = Vector2(lane_x(c.lane,c.y),c.y)
		if street(): patrol.intercept(self,c)
		if c.y>=277:
			if c.has("armor"):
				rescued+=1
				points(250)
				pop(c.pos,"+250 Safe")
			if mode==RANGE_MODE:
				cars.erase(c)
				continue
			cars.erase(c)
			if hostile(c):
				escaped = true
				card.misses+=1
				if c.has("driver"): record_duel(c,false)
				boss_lost = boss_lost or c.boss
				if c.boss: boss_car = null
				penalty(30 if c.boss else 10 if c.kind in [2,6,9] else 5,c.pos)
				if hp<=0: return

const ATTACKS = ["Nitro swerve","Racer swarm","Steel shield","Family convoy","Hyper rush","Drone drop","Shield surge","Double shift","Drift wave","Ram charge","Hot rod rush","Slingshot","Air raid","Roadblock","Twin rods","Grid reboot","Jackknife","Scrap magnet","Raise wrecks","Trailer swing"]

func boss_move(c,dt):
	# Lock each attack when the warning starts. Damage cannot change a telegraphed move.
	var phase = mini(2,int(3*(1-float(c.hp)/c.maxhp)))
	if phase>c.phase:
		c.phase = phase
		c.morph = .6
		sound.fx(12,1.35)
	if c.has("return_lane") and c.boost<.72:
		c.goal = c.return_lane
		c.erase("return_lane")
	c.action-=dt*(1.22 if mode==REMATCH else 1.0)
	if c.action<=1.5 and c.warn==0:
		c.warn = 1
		var alternate = (c.turns+phase)%2
		c.attack = 4+phase if c.kind==14 else c.kind-10+alternate*7
		if phase==2 and c.turns>0:
			c.attack = 11+c.kind-10
		if c.variant==5: c.attack = [12,11,14,15][c.turns%4]
		if mode==REMATCH and c.turns%2==0: c.attack = 11+c.kind-10
		if mode==ARENA: c.attack = 16+titan
		boss_warning = ATTACKS[c.attack]+"!"
		sound.fx(14)
	if c.action>0: return
	c.warn = 0
	c.turns+=1
	boss_warning = ""
	c.action = 5.2-phase*.7
	if mode==REMATCH: spawn(4,0 if c.lane>=2.5 else 5,91)
	match c.attack:
		16:
			c.goal = 5 if c.lane<2.5 else 0
			c.boost = 1.3
			spawn(2,roundi(c.lane),91,4)
		17:
			var absorbed = 0
			for car in cars.duplicate():
				if car!=c and hostile(car) and absorbed<2:
					cars.erase(car)
					burst(car.pos,25)
					absorbed+=1
			c.hp = minf(c.hp+absorbed*2,c.maxhp)
			if absorbed: pop(c.pos,"Repair +%d"%(absorbed*2))
			for lane in [1,4]: spawn(0,lane)
		18:
			for lane in [0,5]:
				var risen = spawn(graveyard.pop_back() if not graveyard.is_empty() else 3,lane)
				risen.ghost = true
				risen.boost = .7
		19:
			c.goal = [0,1,2].pick_random() if c.lane>2.5 else [3,4,5].pick_random()
			c.return_lane = c.lane
			c.boost = 1.55
			spawn(3,5-roundi(c.goal),98,3)
		11:
			c.goal = 5.0 if c.lane<2.5 else 0.0
			c.boost = 1.9
			c.return_lane = c.lane
		12:
			for lane in [0,5]: spawn(0,lane,98,3)
		13:
			spawn(2,(roundi(c.lane)+3)%6,94,2)
			c.shield_time = 1.35
		14:
			for delta in [-1,1]: spawn(7,(roundi(c.lane)+delta+6)%6,84)
		15:
			for car in cars:
				if hostile(car) and car!=c: car.boost = 1.0
			c.shield_time = 1.25
			c.goal = 5-c.lane
		0,4,7:
			c.goal = 4.0 if c.lane<2.5 else 1.0
			c.boost = 1.1 if c.attack==0 else 1.5
			sound.fx(11)
		1,3,5,8:
			var kind = {1:1,3:0,5:4,8:3}[c.attack]
			for side in [-1,1]:
				spawn(kind,(roundi(c.lane)+side+6)%6,minf(c.y,173))
			if c.attack==3:
				quote = "Dom > My family tree has four-wheel drive!"
				quote_time = 2
		2,6:
			c.shield = true
			c.shield_time = 2.2
			if c.attack==6: c.boost = 1.5
		9:
			c.boost = 2.0
			sound.fx(10,1.4)
		10:
			spawn(7,(roundi(c.lane)+3)%6,90)
			c.boost = .95
			c.goal = 3 if c.lane<2.5 else 2
	if c.attack==7: c.return_lane = c.lane

func add_drop(pos,kind):
	if mode==RANGE_MODE: return
	if mode==SURVIVAL and kind==0: kind = 1
	if drops.size()>=4: return
	drops.append({"pos":pos.clamp(Vector2(24,98),Vector2(616,228)),"kind":kind,"life":0.0})

func collect(pos):
	for i in range(drops.size()-1,-1,-1):
		if drops[i].pos.distance_to(pos)<=(29 if p.large else 22):
			claim_drop(i)
			return true
	return false

func claim_drop(i):
	var item = drops.pop_at(i)
	if mode==SURVIVAL and item.kind==0: item.kind = 1
	match item.kind:
		0:
			hp = mini(max_hp(),hp+12)
			pop(item.pos,"+ REPAIR")
		1:
			turbo = 6.0
			cooldown = 0
			pop(item.pos,"+ TURBO")
		_:
			var id = item.kind-1
			stock[id] = mini(stock[id]+1,capacity(id))
			pop(item.pos,"+ "+ammo_name(id))
	sound.fx(9)

func update_extras(dt):
	turbo-=dt
	for i in range(drops.size()-1,-1,-1):
		var item = drops[i]
		item.life+=dt
		item.pos.y+=dt*32
		if item.pos.y>=258 and abs(item.pos.x-tin)<36:
			claim_drop(i)
		elif item.pos.y>281 or item.life>6:
			drops.remove_at(i)
	for i in range(wrecks.size()-1,-1,-1):
		wrecks[i].life+=dt
		if wrecks[i].life>=1.3: wrecks.remove_at(i)

func penalty(cost,pos):
	hp = maxi(0,hp-cost)
	combo = 0
	streak = 0
	reaction = -.65
	combo_time = 0
	flash = .2
	pop(pos,"-%d CITY"%cost)
	sound.fx(12)
	if hp==0:
		change("lost")

func pop(pos,msg):
	effects.append({"pos":pos,"life":0.0,"text":msg,"size":0,"baby":-1})

func burst(pos,size,baby=-1,delay=0.0):
	effects.append({"pos":pos,"life":-delay,"text":"","size":size,"baby":baby})
	flash = maxf(flash,.08)
	if impact_sound<=0:
		sound.fx(8,randf_range(.86,1.12))
		impact_sound = .06

func nearest(pos,limit):
	var result = null
	for c in cars:
		var dist = pos.distance_to(c.pos)
		if hostile(c) and dist<limit:
			result = c
			limit = dist
	return result

func projectiles(dt):
	for s in shots.duplicate():
		s.life+=dt
		if s.has("lock"): s.end = s.lock.pos
		if s.stick!=null:
			s.end = s.stick.pos
		if s.life<s.time: continue
		if s.id>=9:
			shots.erase(s)
			powers.deploy(self,s.end,s.id)
			if hp<=0: return
			continue
		if s.id==3 and s.stick==null:
			s.stick = nearest(s.end,43)
			if s.stick!=null:
				s.time = .65
				s.life = 0
				continue
		if mode==TRAIN:
			burst(s.end,radius(s.id),s.id)
			shots.erase(s)
			practice_impact(s.end,s.id)
			return
		impact(s.end,s.id,s.jumps==0)
		if hp<=0: return
		var next = nearest(s.end,155) if s.jumps>0 else null
		if next!=null:
			s.from = s.end
			s.end = next.pos
			s.jumps-=1
			s.time = .2
			s.life = 0
		else:
			if s.jumps>0: burst(s.end,15,s.id)
			shots.erase(s)

# Score the first blast separately from the chain. Only precision weapons
# qualify, and a detonation that catches a civilian forfeits the skill bonus.
func impact(pos,id,rescue=true):
	var direct = false
	var close_call = false
	var unsafe = false
	var size = radius(id)
	if id in [0,1,4,6]:
		for c in cars:
			var dist = pos.distance_to(c.pos)
			if hostile(c) and dist<=10 and not (c.shield and pos.y>=c.y-4):
				direct = true
			if c.kind>=CIV:
				if dist<=size: unsafe = true
				elif dist<=size+12: close_call = true
	var prior = p.kills
	explode(pos,id,rescue)
	if hp<=0: return
	if id not in [5,7]:
		for span in spans:
			if span.fall<0 and span.pos.distance_to(pos)<=size:
				span.fall = age
				burst(span.pos,23)
				points(100)
		for signpost in signs:
			if not signpost.broken and signpost.pos.distance_to(pos)<=size:
				signpost.broken = true
				signpost.fall = age
				if not p.secret and signs.all(func(post):return post.broken):
					p.secret = true
					notify_unlock("Phantom / Gallery")
				points(50)
				burst(signpost.pos,18)
				pop(signpost.pos,"+50")
	if unsafe or not direct: return
	precision_hits+=1
	card.precision+=1
	p.perfect+=1
	points(50)
	if close_call and p.kills>prior:
		near_misses+=1
		points(150)
		pop(pos+Vector2(0,22),"Near miss +200")
	else:
		pop(pos+Vector2(0,22),"Bullseye +50")

func collapse():
	for span in spans:
		if span.fall<0 or span.landed or age-span.fall<.45: continue
		span.landed = true
		var at = span.pos+Vector2(-span.side*87,36)
		explode(at,2,false,true)
		if hp<=0: return
		pop(at,"Flyover!")
		reel.mark(self,2,"Flyover collapse")

func explode(pos,id,rescue=true,bridge=false):
	var todo = [[pos,false]]
	var kills = 0
	var chain = 0
	var secondary = 0
	var size = 78 if bridge else 29 if id==16 else radius(id)
	var damage = (3.0 if id in [2,3,10,18] else 2.0 if id==9 else 1.0)+.32*level(0)
	burst(pos,minf(size,104),id if rescue else -1)
	while todo.size()>0:
		var blast = todo.pop_front()
		var center = blast[0]
		if chain>0:
			size = 91 if blast[1] else 55 if id==3 else 47
			damage = 3 if blast[1] else 1
		for c in cars.duplicate():
			var dist = center.distance_to(c.pos)
			if dist>size+(14 if c.boss else 0): continue
			if not hostile(c):
				if bridge or id in [7,16] or chain>0 or c.kind==5: continue
				if c.get("armor",0)>0:
					c.armor = 0
					pop(c.pos,"Armour lost")
					continue
				hurt = true
				card.civilians+=1
				if mode==0 and not replay: p.clean = false
				cars.erase(c)
				penalty(25 if c.kind==WALK else 10,c.pos)
				pop(c.pos+Vector2(0,-14),"EJECT!")
				effects.append({"pos":c.pos,"life":0.0,"size":0,"text":"","baby":8})
				say(1,[0,2,3,5].pick_random())
				if hp<=0: return
				continue
			if id in [11,13] and chain==0:
				continue
			if id==5 and chain==0:
				c.stun = 3.5
				continue
			if c.shield and id!=7 and not (id==16 and chain==0 and not c.boss) and center.y>=c.y-4:
				pop(c.pos,"BLOCK")
				continue
			if id==7 and c.boss: continue
			var dealt = 100 if id==7 or (id==16 and chain==0 and not c.boss) else damage
			if c.boss and mode in [RUSH,ARENA,REMATCH] and chain==0 and c.warn and dist<16:
				dealt+=2
				pop(c.pos-Vector2(0,20),"Counter!")
				if c.hp<=dealt: rush_break = true
				# A counter at the end of the telegraph also cancels the attack.
				elif c.action<.48:
					c.warn = 0
					c.action = 3.2
					c.turns+=1
					boss_warning = ""
					c.stun = .6
					announce("Attack cancelled!")
			c.hp-=dealt
			if chain==0:
				impact_at = c.pos
				hit_timer = .16
			c.hit = .13
			if c.hp>0: continue
			cars.erase(c)
			if c.get("captain",false):
				points(750)
				pop(c.pos,"Captain +750")
			if c.get("wanted",false):
				if c.has("driver"): record_duel(c,true)
				patrol.count+=1
				points(500)
				pop(c.pos,"+500 Bounty")
				sound.fx(9,.88)
			kills+=1
			if chain>0: secondary+=1
			combo+=1
			card.peak = maxi(card.peak,combo)
			card.kills+=1
			streak+=1
			if streak>=streak_goal and not streak_won:
				streak_won = true
				profile.earn(25)
				reaction = .8
				pop(Vector2(320,110),"Streak! +25 coins")
			p.kills+=1
			if mode==ARENA and not c.boss and graveyard.size()<12: graveyard.append(c.kind)
			if not c.has("rig") and c.variant<0 and not (p.cars & (1<<c.kind)):
				p.cars |= 1<<c.kind
				if c.boss:
					notify_unlock("Boss artwork")
					if profile.suit_count()==7: notify_unlock("Viper suit")
			if p.kills==1: profile.award(0)
			if p.kills==100: profile.award(1)
			if c.boss:
				boss_car = null
				p.boss_wins+=1
				card.bosses+=1
				if p.boss_wins==10: profile.award(10)
				fallen = c.kind-10
				knockout = .95 if not p.lite else .32
				reaction = .9
				announce("Boss totalled!  +3000")
				if p.voice_level>0:
					sound.radio.stop()
					sound.speak(3,3)
					quote = "Announcer > Knockout!"
					quote_time = 2.0
				else: say(2,5)
				sound.fx(12)
			if c.kind==14 and wave==50 and mode==0: profile.award(6)
			var value = 100+int(c.y<133)*50+int(c.boost>0 or c.kind==7)*50+50*(kills-1)+int(chain>0)*75+int(c.boss)*3000
			value*=multiplier()*(2 if frenzy>0 else 1)
			points(value)
			profile.earn(30 if c.boss else 2)
			power = minf(100,power+(4+multiplier())*(1+level(5)*.18))
			# Resolve collisions immediately, then stagger the visible chain.
			var delay = minf(.25,chain*.045)
			burst(c.pos,81 if c.boss else 67 if c.variant==4 else 35,-1,delay)
			if wrecks.size()<(3 if p.lite else 9):
				wrecks.append({"rig":c.get("rig",-1),"variant":c.variant,"kind":c.kind,"pos":c.pos,"life":-delay,"sign":1 if int(c.lane)%2 else -1})
			pop(c.pos,"+%d"%value)
			todo.append([c.pos,c.variant==4])
			if combo in [3,6,10,20]:
				combo_text = {3:"Double trouble",6:"Triple threat",10:"Road royalty",20:"Family legend"}[combo]
				combo_time = 1.45
				sound.fx(9,1+.04*multiplier())
				if combo in [3,10,20] and p.voice_level>0: sound.speak(3,[3,10,20].find(combo))
				elif quote_time<=0: say(1,4)
			if c.boss or (p.kills-wave_kills)%6==0:
				var reward = randi_range(0 if hp<max_hp() else 1,4)
				if c.boss: reward = 0
				var item = reward if reward<2 else (8 if randf()<.06 else randi_range(2,7))
				add_drop(c.pos,item)
		chain+=1

	if kills>0 and id==18:
		profile.earn(8*kills)
		pop(pos+Vector2(0,24),"+$%d rebate"%(8*kills))
		sound.fx(9,1.15)
	if kills>p.best_chain and mode!=RANGE_MODE:
		p.best_chain = kills
		if kills>=5 and not "Pileup pro" in p.awards: profile.award(8)
	if kills>0:
		reel.mark(self,100 if knockout>0 else kills,"Boss knockout" if knockout>0 else "%d car pileup"%kills if kills>1 else "Wreck of the wave")
	if kills>0 and not p.lite and mode not in [TRAIN,RANGE_MODE,SURVIVAL] and knockout<=0 and remaining==0 and not boss_pending and combo>=3 and not cars.any(func(car):return car.kind<CIV):
		slow_finish = .72
		last_hit = pos
	if kills>=10 and secondary>0: profile.award(3)
	if kills>=2:
		announce("%d car pileup!"%kills)
		if quote_time<=0: say(2,4)

func finish_wave():
	if mode==TRAIN: return
	if boss_lost:
		change("lost")
		return
	card.clears+=1
	rating = 1+int(not hurt)+int(not escaped)
	if not hurt: profile.award(2)
	points(int(not hurt)*500+int(not escaped)*500)
	bonus = 30+int(not hurt)*15+int(not escaped)*15
	if mode==0 and not replay: bonus+=5*mini(5,p.prestige)
	profile.earn(bonus)
	if mode==WEEKLY:
		victory = [not hurt,not escaped,precision_hits>=8][p.week%3]
		if victory and not p.weekly_won:
			p.weekly_won = true
			profile.earn(150)
			notify_unlock("Weekly +150 coins")
	if mode==ARENA:
		victory = true
		if not (p.crowns & (1<<titan)):
			profile.earn(100)
			p.crowns |= 1<<titan
			notify_unlock("Karen unlocked!" if p.crowns==7 else "First win / +100")
	if mode==SECRET:
		victory = true
		if not p.phantom:
			p.phantom = true
			profile.earn(200)
	if mode==REMATCH:
		victory = true
		if not p.revenge & (1<<rematch):
			p.revenge |= 1<<rematch
			profile.earn(125)
			profile.award(14)
	if mode==RUSH and wave==45:
		victory = true
		profile.earn(100)
	coins_gained = p.coins-wave_coins
	hp = mini(max_hp(),hp+10)
	if mode==DAILY:
		p.medal = maxi(p.medal,rating)
		if rating==3 and not p.daily_gold:
			p.daily_gold = true
			notify_unlock("Prism trail")
	if mode==TOUR:
		p.route = maxi(p.route,wave+1)
		if wave==30: p.tour = 1
		elif wave>=p.tour: p.tour = wave+1
		if rescued==2 and not (p.rescues & (1<<tour_city())):
			p.rescues |= 1<<tour_city()
			notify_unlock("Convoy badge")
		if wave%10==0: hp = max_hp()
		if wave==30:
			var golden = p.rescues==7
			p.endings |= 3 if golden else 1
			comic(10 if golden else 9)
			return
	if mode==0:
		var before = profile.suit_count()
		p.stars[wave-1] = maxi(rating,p.stars[wave-1])
		if before==5 and profile.suit_count()>=6:
			notify_unlock("Ghost suit")
			if profile.suit_count()==7: notify_unlock("Viper suit")
		if replay:
			sound.fx(9)
			change("clear")
			return
		p.best = maxi(p.best,wave+1)
		if wave==40 and profile.suit_count()>=6: notify_unlock("Ghost suit")
		if wave in profile.GATES: notify_unlock(profile.SUITS[profile.GATES.find(wave)]+" suit")
		if wave%10==0:
			if p.clean: profile.award(5)
			p.clean = true
			hp = max_hp()
		p.wave = wave%50+1
		if wave==50:
			p.prestige+=1
			notify_unlock("Prestige %d / Pit Devils"%p.prestige)
			profile.award(7)
			comic(5)
			return
	sound.fx(9)
	change("clear")

func _process(dt):
	beta.sample(screen in ["drive","race"],Time.get_ticks_usec())
	clock+=dt
	boot = maxf(0,boot-dt)
	if screen=="menu": idle+=dt
	page_age+=dt
	if not notices.is_empty() and screen in ["drive","clear","win","missions","podium"] and knockout<=0 and intro<=0:
		notice_time-=dt
		if notice_time<=0:
			notices.pop_front()
			notice_time = 2.3
	if screen in ["race","pit"] or (screen=="feedback" and beta.origin=="pit"):
		sound.music(14 if race.derby else [13,8,11][race.track],dt,screen!="race")
		if screen=="race": race.tick(self,minf(dt,.06))
		queue_redraw()
		return
	var paused = (screen=="feedback" and beta.origin=="pause") or (screen=="report" and card.origin=="pause") or screen=="pause" or (screen=="mixer" and mixer_from=="pause")
	var racing = screen=="drive" or paused
	var track = 7 if frenzy>0 else 6 if (boss_car!=null if mode==SURVIVAL else wave%5==0) else 8 if street() else area+1
	if mode in [SURVIVAL,RANGE_MODE,DAILY] and frenzy<=0 and boss_car==null: track = 12
	if mode in [0,1,TOUR] and wave%5==0 and wave%10==0 and frenzy<=0: track = 14
	if mode in [1,PURSUIT,DUO] and wave%5 in [3,4] and frenzy<=0: track = 13
	if mode==TOUR and frenzy<=0 and wave%5!=0: track = 9+tour_city()
	if screen=="comic": track = 9+mini(chapter-6,2) if chapter>=6 else mini(chapter+1,5)
	sound.music(track if racing or screen=="comic" else 0,dt,paused and screen!="mixer")
	queue_redraw()
	if screen!="drive": return
	dt = minf(dt,.08)
	if mode!=TRAIN and intro<=0: reel.tick(self,dt)
	if slow_finish>0:
		slow_finish = maxf(0,slow_finish-dt)
		dt*=.34
	if knockout>0:
		knockout = maxf(0,knockout-dt)
		return
	reaction = move_toward(reaction,0,dt)
	if intro>0:
		intro = maxf(0,intro-dt)
		return
	if boss_pending and not intro_played and age>=5.0:
		intro_played = true
		intro = 1.65
		sound.fx(10,.72)
		return
	age+=dt
	card.seconds+=dt
	hit_timer-=dt
	if rush_reply>0:
		rush_reply-=dt
		if rush_reply<=0 and boss_car!=null:
			quote = "Tin > "+["Check your mirror.","We brought twins.","Rock meets rattle.","Buckle up, cousin.","Reboot incoming."][area]
			quote_time = 2.3
	throw_time-=dt
	combo_time-=dt
	impact_sound-=dt
	banner_time-=dt
	quote_time-=dt
	flash-=dt
	frenzy-=dt
	cooldown-=dt
	save_timer-=dt
	if dirty and save_timer<=0:
		profile.save()
		dirty = false
		save_timer = 2
	var direction = int(Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A))
	tin = clampf(tin+clampf(direction+pad_move,-1,1)*dt*270,40,600)
	if stick.length()>.18:
		touch = true
		aim = (aim+stick.limit_length()*dt*305).clamp(Vector2(8,80),Vector2(632,286))
	walk_time = walk_time+dt if abs(tin-last_tin)>.1 else 0
	last_tin = tin
	update_extras(dt)
	if wild_event>=0 and age>=21 and not ending:
		announce(["Pit crew / Repair drop","Hot pursuit / Two speedsters","Nitro delivery / Grab it!"][wild_event])
		if wild_event==1:
			for edge in [0,5]: spawn(4,edge)
		else: add_drop(Vector2(320,120),int(wild_event==2))
		wild_event = -1
	if mode==TOUR: tour_events()
	if mode==SURVIVAL: powers.survival(self)
	if mode==RANGE_MODE and age>=powers.incoming:
		powers.incoming = age+3.7
		for lane in [1,2,3,4]:
			var dummy = spawn(2,lane,116+18*(lane%2))
			dummy.speed = 16
	if street(): patrol.tick(self,dt)
	traffic(dt)
	if screen!="drive": return
	powers.tick(self,dt)
	if screen!="drive": return
	collapse()
	if screen!="drive": return
	if held>=0: fire()
	projectiles(dt)
	for i in range(effects.size()-1,-1,-1):
		effects[i].life+=dt
		if effects[i].life>1.32: effects.remove_at(i)
	if mode not in [TRAIN,RANGE_MODE,SURVIVAL] and fields.is_empty() and screen=="drive" and not boss_pending and remaining==0 and not cars.any(func(c): return c.kind<CIV):
		ending = true
		if shots.is_empty():
			clear_delay+=dt
			if clear_delay>=1.3: finish_wave()
