extends RefCounted

signal unlocked(title)
const SUITS = ["Sunset","Nitro","Neon","Inferno","Circuit","Ghost","Viper"]
const GATES = [0,5,10,20,40]
const PATH = "user://family-v1.json"
const TITLES = ["First Delivery","Daddy Issues","Responsible Parent","Family Reunion","Child Benefits","No Claims Bonus","Artificial Idiocy","World's Okayest Dad"]
var defaults = {"version":1,"wave":1,"best":1,"coins":0,"earned":0,"kills":0,"outfit":0,"clean":true,
	"cars":0,"tasks":0,"perfect":0,"rush_best":0,"week":0,"weekly_best":0,"weekly_won":false,
	"large":false,"sensitivity":1,"lights":true,"music_level":7,"fx_level":7,"voice_level":0,
	"difficulty":1,"daily_day":0,"daily_best":0,"medal":0,"daily_gold":false,
	"stars":[], "lite":false, "up":[0,0,0,0,0,0,0],"scores":[0,0,0,0,0],"awards":[],"sound":true,"assist":true,"crt":false}
var data = defaults.duplicate(true)

func _init():
	defaults.stars.resize(50)
	defaults.stars.fill(0)
	data = defaults.duplicate(true)

func suit_count():
	var count = 0
	for gate in GATES:
		if data.best>gate: count+=1
	if count==5 and data.stars.reduce(func(a,b):return a+b,0)>=100:
		count+=1
		if (data.cars & 31744)==31744: count+=1
	return count

func load_save():
	if not FileAccess.file_exists(PATH):
		return
	var parser = JSON.new()
	if parser.parse(FileAccess.get_file_as_string(PATH)) != OK or not parser.data is Dictionary:
		return
	var raw = parser.data
	if raw.get("version") != 1:
		return
	for key in defaults:
		var v = raw.get(key)
		if v is bool and defaults[key] is bool:
			data[key] = v
		elif (v is float or v is int) and defaults[key] is int and v >= 0 and v < 1e14:
			data[key] = int(v)
		elif v is Array and defaults[key] is Array:
			if key == "awards":
				for id in v:
					if id in TITLES and id not in data.awards:
						data.awards.append(id)
			elif v.size() == defaults[key].size():
				for j in v.size():
					if v[j] is float or v[j] is int:
						data[key][j] = clampi(int(v[j]),0,5 if key=="up" else 3 if key=="stars" else 99999999999)
	data.wave = clampi(data.wave,1,50)
	data.best = clampi(data.best,data.wave,51)
	for key in ["music_level","fx_level","voice_level"]:
		data[key] = mini(data[key],10)
	data.sensitivity = mini(data.sensitivity,2)
	data.cars &= 32767
	data.tasks &= 15
	data.difficulty = mini(data.difficulty,2)
	data.medal = mini(data.medal,3)
	# Beta 2 saves record clears, but do not record the two optional objectives.
	for i in data.best-1:
		data.stars[i] = maxi(data.stars[i],1)

	data.outfit = clampi(data.outfit,0,suit_count()-1)

func rollover(day):
	if data.daily_day!=day:
		data.daily_day = day
		data.daily_best = 0
		data.medal = 0

func weekly_reset(day):
	# Monday at midnight UTC. The Unix epoch began on Thursday.
	var id = (day+3)/7
	if data.week!=id:
		data.week = id
		data.weekly_best = 0
		data.weekly_won = false

func save():
	var file = FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func award(i):
	if TITLES[i] not in data.awards:
		data.awards.append(TITLES[i])
		unlocked.emit(TITLES[i])
		return TITLES[i]
	return ""

func earn(amount):
	data.coins += amount
	data.earned += amount
	if data.earned >= 10000:
		award(4)
