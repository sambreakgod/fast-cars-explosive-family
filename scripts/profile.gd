extends RefCounted

signal unlocked(title)
const SUITS = ["Sunset","Nitro","Neon","Inferno","Circuit","Ghost","Viper"]
const GATES = [0,5,10,20,40]
const PATH = "user://family-v1.json"
const TITLES = ["First Delivery","Daddy Issues","Responsible Parent","Family Reunion","Child Benefits","No Claims Bonus","Artificial Idiocy","World's Okayest Dad","Pileup pro","Full house","Boss breaker","Finish line","Scrap king","Golden keys","Vengeance"]
var sandbox = false
var defaults = {"ride":0,"mods":[0,0,0,0,0,0,0,0,0,0,0,0,0,0,0],"xp":0,"driver":0,"gift":0,
	"contract":0,"progress":0,"paid":false,"laps":[0,0,0],"derby_ms":0,"ribbons":0,"revenge":0,"duel_best":0,
	"markers":false,"guard":false,"record":[0,0],"boost":0,"duels":0,"losses":0,"prestige":0,"version":1,"wave":1,"best":1,"coins":0,"earned":0,"kills":0,"outfit":0,"clean":true,
	"cars":0,"tasks":0,"perfect":0,"lab_used":0,"boss_wins":0,"best_chain":0,"paint":0,"tour":1,"route":1,"tour_score":0,"rescues":0,"endings":0,"gear":0,"lab_up":[0,0,0,0,0,0],"midnight":0,
	"survival_time":0,"survival_best":0,"crowns":0,"arena_best":0,"street_best":[0,0],"rush_best":0,"week":0,"weekly_best":0,"weekly_won":false,
	"large":false,"sensitivity":1,"lights":true,"hair":0,"shades":0,"arm":0,"secret":false,"phantom":false,"phantom_best":0,
	"music_level":7,"fx_level":7,"voice_level":0,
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
	apply_data(parser.data)

func apply_data(raw):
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
						data[key][j] = clampi(int(v[j]),0,5 if key=="up" else 3 if key in ["stars","lab_up"] else 99999999999)
	data.wave = clampi(data.wave,1,50)
	data.best = clampi(data.best,data.wave,51)
	for key in ["music_level","fx_level","voice_level"]:
		data[key] = mini(data[key],10)
	for key in ["hair","shades","arm"]: data[key] = mini(2,data[key])
	data.sensitivity = mini(data.sensitivity,2)
	data.tour = clampi(data.tour,1,30)
	data.route = clampi(data.route,data.tour,31)
	data.rescues &= 7
	data.endings &= 3
	data.gear &= 63
	data.boost &= 60
	data.gear &= ~data.boost
	if data.best<51: data.prestige = 0
	elif not data.prestige: data.prestige = 1
	data.lab_used &= 63
	if data.paint<0 or data.paint>4 or (data.paint==3 and data.duels<3) or (data.paint==4 and not data.prestige) or (data.paint==1 and data.lab_used!=63) or (data.paint==2 and data.boss_wins<10):
		data.paint = 0
	data.midnight &= 63 if data.survival_time>=180 else 7 if data.survival_time>=60 else 0
	data.crowns &= 15
	data.cars &= 32767
	data.ribbons &= 7
	data.revenge &= 31
	if data.ride>14 or not ((data.cars|1) & (1<<data.ride)): data.ride = 0
	data.driver = mini(data.driver,int(data.xp>=100)+int(data.xp>=300))
	for i in 15:
		data.mods[i] = mini(215,data.mods[i])
		if data.mods[i]%6==5 and not data.ribbons & (1<<(i%3)): data.mods[i]-=5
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
	if sandbox: return true
	# Stage the whole document before replacing the last working save.
	var temp = PATH+".tmp"
	var file = FileAccess.open(temp,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.flush()
		var written = file.get_error()==OK
		file.close()
		return written and DirAccess.rename_absolute(temp,PATH)==OK
	return false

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

# The digest detects accidental damage. Backups contain JSON, never objects.
func transfer_code():
	var body = Marshalls.utf8_to_base64(JSON.stringify(data))
	return "FCE1."+body+"."+body.sha256_text().left(16)

func inspect_code(text):
	if text.length()>16000: return null
	var parts = text.strip_edges().split(".")
	if parts.size()!=3 or parts[0]!="FCE1" or parts[1].sha256_text().left(16)!=parts[2]: return null
	var parser = JSON.new()
	if parser.parse(Marshalls.base64_to_utf8(parts[1]))!=OK: return null
	var raw = parser.data
	if not raw is Dictionary or raw.get("version")!=1: return null
	var trial = get_script().new()
	trial.apply_data(raw)
	# Validate older exports against their original schema before adding new fields.
	var additions = ["ride","mods","xp","driver","gift","contract","progress","paid","laps","derby_ms","ribbons","revenge","duel_best","markers","guard","record","boost","duels","losses","prestige","street_best","crowns","arena_best","gear","lab_up","midnight","survival_time","survival_best","lab_used","boss_wins","best_chain","paint","tour","route","tour_score","rescues","endings"]
	for key in additions:
		if not raw.has(key): trial.data.erase(key)
	# Reject malformed fields instead of silently resetting part of a profile.
	if trial.transfer_code()!=text.strip_edges(): return null
	for key in additions:
		if not raw.has(key): trial.data[key] = trial.defaults[key]
	if trial.data.best==51 and not trial.data.prestige: trial.data.prestige = 1
	return trial.data

func restore(checked):
	if checked==null: return false
	var backup = FileAccess.open("user://before-import.txt",FileAccess.WRITE)
	if not backup: return false
	backup.store_string(transfer_code())
	backup.flush()
	if backup.get_error()!=OK: return false
	backup.close()
	var previous = data
	data = checked.duplicate(true)
	if save(): return true
	data = previous
	return false
