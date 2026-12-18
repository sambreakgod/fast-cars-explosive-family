extends RefCounted

const PATH = "user://family-v1.json"
const TITLES = ["First Delivery","Daddy Issues","Responsible Parent","Family Reunion","Child Benefits","No Claims Bonus","Artificial Idiocy","World's Okayest Dad"]
var defaults = {"version":1,"wave":1,"best":1,"coins":0,"earned":0,"kills":0,"outfit":0,"clean":true,
	"up":[0,0,0,0,0,0,0],"scores":[0,0,0,0,0],"awards":[],"sound":true,"assist":true,"crt":false}
var data = defaults.duplicate(true)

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
						data[key][j] = clampi(int(v[j]),0,5 if key=="up" else 99999999999)
	data.wave = clampi(data.wave,1,50)
	data.best = clampi(data.best,data.wave,51)
	data.outfit = clampi(data.outfit,0,2)

func save():
	var file = FileAccess.open(PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func award(i):
	if TITLES[i] not in data.awards:
		data.awards.append(TITLES[i])
		return TITLES[i]
	return ""

func earn(amount):
	data.coins += amount
	data.earned += amount
	if data.earned >= 10000:
		award(4)
