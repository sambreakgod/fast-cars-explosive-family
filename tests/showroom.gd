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
	old.data.cars = 1028
	for field in ["ride","mods","xp","driver","gift","contract","progress","paid","laps","derby_ms","ribbons","revenge","duel_best"]:
		old.data.erase(field)
	var save = g.profile.inspect_code(old.transfer_code())
	check(save!=null and save.cars==1028 and save.ride==0,"migrate")
	g.p.cars = save.cars
	g.select("showroom")
	g.select("newer")
	g.select("sprint")
	check(g.screen=="showroom" and g.p.ride==0,"locked")
	g.select("newer")
	for id in ["respray","aero","rim","neon"]: g.select(id)
	check(g.p.ride==2 and g.p.mods[2]==79 and g.p.mods[0]==0,"custom")
	g.select("sprint")
	check(g.screen=="race" and g.race.health==3,"launch")
	g.race.countdown = 0
	g.race.traffic = [{"lane":1,"kind":0,"z":.91}]
	g.race.tick(g,.02)
	check(g.race.health==2,"collision")
	g.race.nitro(g)
	g.race.traffic = [{"lane":1,"kind":0,"z":.91}]
	g.race.tick(g,.02)
	check(g.race.rams==1 and g.race.health==2,"ram")
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var elapsed = g.race.elapsed
	g._process(.1)
	check(g.screen=="pit" and g.race.elapsed==elapsed,"pause")
	g.select("continue_race")
	g.race.health = 1
	g.race.immunity = 0
	g.race.boost = 0
	g.race.traffic = [{"lane":1,"kind":0,"z":.91}]
	g.race.tick(g,.02)
	check(g.screen=="podium" and not g.race.won,"defeat")
	g.select("showroom")
	for course in 3:
		g.race.track = course
		g.select("sprint")
		for tick in 2200:
			if g.screen!="race": break
			var r = g.race
			if r.countdown<=0 and r.fuel>=50 and r.boost<=0: r.nitro(g)
			if tick%6==0:
				var safe = [0,1,2,3]
				for car in r.traffic:
					if car.z>.28 and car.kind>=0: safe.erase(car.lane)
				if not safe.is_empty() and not r.destination in safe: r.destination = safe[0]
			g._process(1.0/60)
		print("Sprint ",course," time ",g.race.elapsed," HP ",g.race.health)
		check(g.screen=="podium" and g.race.won and g.p.laps[course]>0,"race "+str(course))
		g.select("showroom")
	check(g.p.ribbons==7 and "Golden keys" in g.p.awards,"gold")
	for i in 4: g.select("respray")
	check(g.part(0)==5,"legend livery")
	g.select("derby")
	g.race.elapsed = 31
	g.race.rams = 12
	g.race.settle(g,false)
	var money = g.p.coins
	g.race.settle(g,false)
	check(g.p.coins==money and g.p.derby_ms==31000 and "Scrap king" in g.p.awards,"derby once")
	g.select("paddock")
	g.select("daily_cash")
	g.select("daily_cash")
	check(g.p.coins==money+50,"daily once")
	g.p.progress = 40
	g.select("contract_cash")
	g.select("contract_cash")
	check(g.p.coins==money+225,"weekly once")
	g.select("pilot")
	check(g.p.driver==1,"skill unlock")
	g.select("revenge1")
	check(g.screen=="paddock","locked duel")
	g.select("revenge0")
	g.intro_played = true
	g.age = 6
	g.traffic(.01)
	check(g.mode==g.REMATCH and g.boss_car.hp==16,"boss armour")
	var boss = g.boss_car
	g.boss_move(boss,1)
	check(boss.warn and boss.attack==11,"warning")
	g.boss_move(boss,1)
	check(g.cars.size()>1,"escort")
	for i in 20:
		if not g.boss_car: break
		g.explode(boss.pos,2)
	g.finish_wave()
	check(g.victory and g.p.revenge==1 and g.p.wave==1,"won")
	old = g.profile.get_script().new()
	old.load_save()
	check(old.data.mods[2]==83 and old.data.driver==1 and old.data.ribbons==7 and old.data.revenge==1,"reload")
	check(g.profile.inspect_code(g.profile.transfer_code())!=null,"transfer")
	g.p.best = 5
	g.p.wave = 5
	g.start(0)
	g.finish_wave()
	var before = [g.wave,g.hp,g.score,g.p.wave]
	g.select("bonus_race")
	check(g.screen=="race" and g.race.origin=="clear","bonus entry")
	g.race.settle(g,false)
	g.select("race_done")
	check(g.screen=="clear" and before==[g.wave,g.hp,g.score,g.p.wave],"return to results")
	g.select("next")
	check(g.wave==6 and g.screen=="drive","campaign continues")
	g.age = 22
	g.wild_event = 2
	g._process(.01)
	check(g.wild_event==-1 and g.drops.size()==1,"random event")
	print("SHOWROOM: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)
