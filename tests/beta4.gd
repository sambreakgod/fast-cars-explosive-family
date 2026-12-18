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
	g.select("story")
	check(g.screen=="comic" and g.chapter==0,"opening")
	g._process(6)
	check(g.panel==1 and g.age==0,"auto advance without traffic")
	g.select("skip")
	check(g.screen=="drive" and g.wave==1,"skip opening")
	var normal = g.scheduled
	g.select("difficulty")
	g.start(0)
	check(g.scheduled>normal,"overdrive density")
	g.select("difficulty")
	g.start(0)
	check(g.scheduled<normal,"cruise density")
	for city in 5:
		g.wave = 10+10*city
		g.begin_wave()
		g.finish_wave()
		if city<4: g.select("next")
		check(g.screen=="comic" and g.chapter==city+1,"city transition %d"%city)
		for row in g.PANELS[g.chapter]: g.select("advance")
		check(g.screen==("drive" if city<4 else "win"),"story resume %d"%city)
	g.p.stars.fill(2)
	check(g.profile.suit_count()==6,"secret suit")
	g.p.outfit = 5
	g.start(1)
	var van = g.spawn(g.CIV,2,150)
	check(g.civilian_risk(van.pos,0) and not g.civilian_risk(van.pos,7),"civilian warning and safe nuke")
	check(not g.civilian_risk(Vector2(56,220),2),"clear blast zone")
	g.cars.clear()
	var police = g.spawn(0,0,92,0)
	var truck = g.spawn(2,1,92,1)
	var lorry = g.spawn(2,2,92,2)
	var hover = g.spawn(0,3,92,3)
	police.time = 2.39
	truck.time = 3.19
	g.traffic(.02)
	check(police.goal!=0 and police.boost>0,"intercept")
	check(truck.boost>1 and truck.hp==3,"charge")
	check(lorry.shield,"armour")
	check(hover.lane!=3,"flight")
	g.power = 100
	g.activate()
	g._process(.1)
	check(g.frenzy>7 and g.power==0,"super activation")
	g.p.up.fill(5)
	g.select("daily")
	check(g.hp==100 and g.level(1)==0,"stock gear")
	var first = roster()
	g.select("retry")
	check(first==roster(),"repeatable daily roster")
	g.points(250)
	g.finish_wave()
	check(g.p.medal==3 and g.p.daily_gold and g.p.daily_best==1250,"gold and daily record")
	check(g.p.wave==1 and g.p.scores[0]!=1250,"separate checkpoint and scores")
	var fresh = load("res://scripts/profile.gd").new()
	fresh.load_save()
	check(fresh.data.daily_best==1250 and fresh.data.outfit==5 and fresh.data.difficulty==0,"new save fields")
	fresh.rollover(fresh.data.daily_day+1)
	check(fresh.data.medal==0 and fresh.data.daily_best==0 and fresh.data.daily_gold,"midnight rollover")
	print("BETA 4: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)

func roster():
	var result = []
	for i in 10:
		g.age = g.next_spawn
		g.traffic(.01)
		var lead = g.cars[0]
		result.append([lead.kind,lead.variant,lead.goal,lead.speed])
		g.cars.clear()
	return result
