extends SceneTree

var g
var checks = 0
var failed = 0

func check(ok, description):
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",description)

func _initialize():
	call_deferred("run")

func run():
	if OS.get_environment("FAMILY_TEST")!="isolated" or not OS.get_user_data_dir().contains("family-test"):
		quit(2)
		return
	g = load("res://game.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	var old = g.profile.get_script().new()
	old.data.best = 51
	old.data.stars.fill(1)
	old.data.gear = 63
	for key in ["boost","duels","losses","prestige","record"]: old.data.erase(key)
	var imported = g.profile.inspect_code(old.transfer_code())
	check(imported!=null and imported.gear==63 and imported.prestige==1,"1.4 transfer")
	g.change("lab")
	g.p.gear = 63
	g.select("bank")
	for i in range(2,6):
		g.select("sample"+str(i))
		g.select("equip")
		check(g.weapon(i+1)==13+i and not (g.p.gear & (1<<i)),"exclusive loadout")
		check(g.sound.effects[i+21]!=null,"launch cue")
	g.select("range")
	check(g.ammo==6 and g.stock[6]==-1,"range loadout")
	var car = g.spawn(2,2,170)
	g.powers.deploy(g,car.pos,15)
	for i in 4:
		g.powers.tick(g,.53)
	check(g.shots.size()==4,"salvo")
	g.projectiles(.24)
	check(not g.cars.has(car),"tank wreck")
	g.fields.clear()
	var van = g.spawn(g.CIV,3,170)
	car = g.spawn(2,2,170)
	var victim = g.spawn(0,3,170)
	g.powers.deploy(g,car.pos,16)
	g.powers.tick(g,.3)
	check(car.pos.x>g.lane_x(2,170),"hijack motion")
	g.powers.tick(g,.3)
	check(g.cars.size()==1 and g.cars.has(van),"ram protects civilian")
	car = g.spawn(0,2,170)
	g.powers.deploy(g,car.pos,17)
	g.traffic(.1)
	check(car.y<170 and van.y>170,"reverse only hostiles")
	var wallet = g.p.coins
	g.powers.deploy(g,car.pos,18)
	check(g.p.coins==wallet+10 and g.cars.has(van),"rebate and normal loot")
	g.change("lab")
	check(g.p.coins==0 and g.p.boost==60,"practice isolation")
	g.start(g.PURSUIT)
	g.age = 1
	g.traffic(.01)
	var racer = g.cars[0]
	var quote = g.quote
	g.explode(racer.pos,2)
	check(g.p.duels==1 and g.p.record[0]==1,"first bounty")
	g.start(g.PURSUIT)
	g.age = 1
	g.traffic(.01)
	g.cars[0].y = 278
	g.traffic(.01)
	check(g.p.losses==1 and g.p.record[1]==2,"escaped")
	g.start(g.PURSUIT)
	g.age = 1
	g.traffic(.01)
	check(g.cars[0].driver==0 and quote!=g.quote,"rematch")
	g.start(g.DAILY)
	g.p.daily_day = 3
	g.fire()
	check(g.cooldown<.5 and g.weapon(6)==6,"daily rapid")
	g.p.daily_day = 4
	g.age = 1
	g.traffic(.01)
	check(g.cars[0].speed>24+g.area*3,"daily turbo")
	g.p.daily_day = 5
	check(g.radius(0)==45,"daily wide")
	g.p.best = 50
	g.p.wave = 50
	g.start(0)
	g.finish_wave()
	check(g.p.prestige==1 and g.p.wave==1,"prestige")
	g.p.duels = 3
	g.select("paint")
	check(g.p.paint==3,"pit bots")
	g.select("paint")
	check(g.p.paint==4,"pit devils")
	var saved = g.profile.get_script().new()
	saved.load_save()
	check(saved.data.prestige==1 and saved.data.boost==60 and saved.data.record==[1,2],"reload")
	for i in 4:
		check(load("res://audio/voice3_%d.ogg"%i).get_length()>.15,"announcer")
	print("THROTTLE: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)
