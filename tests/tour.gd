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
	old.data.gear = 63
	for field in ["route","tour","rescues","endings","tour_score"]:
		old.data.erase(field)
	var imported = g.profile.inspect_code(old.transfer_code())
	check(imported!=null and imported.tour==1 and imported.gear==63,"1.3 transfer")
	g.change("tour")
	g.select("leg1")
	check(g.screen=="tour","locked city")
	g.select("leg0")
	check(g.screen=="comic" and g.chapter==6,"Miami")
	g.select("skip")
	check(g.screen=="drive" and g.wave==1,"first wave")
	g.age = 9
	g.tour_events()
	var van = g.cars[0]
	check(g.cars.size()==2 and van.armor==1,"convoy")
	g.impact(van.pos,0)
	check(van.armor==0 and not g.hurt,"armor")
	g.impact(van.pos,0)
	check(g.hurt and g.hp==90,"convoy penalty")
	g.age = 10
	check(g.storm(),"weather starts")
	g.age = 23
	g.tour_events()
	check(g.ambush and g.cars.any(func(c):return c.get("captain",false)),"ambush")
	g.wave = 10
	g.finish_wave()
	g.select("next")
	check(g.chapter==7 and g.p.tour==11,"Dubai movie")
	g.select("skip")
	g.change("tour")
	g.select("leg0")
	g.select("skip")
	g.finish_wave()
	check(g.p.tour==11,"checkpoint survives earlier replay")
	g.wave = 30
	g.begin_wave()
	g.finish_wave()
	check(g.chapter==9 and g.p.endings==1,"standard ending")
	g.select("skip")
	check(g.screen=="win","tour victory")
	for n in [1,11,21]:
		g.start(g.TOUR,n)
		g.age = 9
		g.tour_events()
		for c in g.cars: c.y = 276.99
		g.traffic(.05)
		check(g.rescued==2,"escort in city %d"%n)
		g.finish_wave()
	check(g.p.rescues==7,"all badges")
	g.wave = 30
	g.begin_wave()
	g.finish_wave()
	check(g.chapter==10 and g.scene_open(11),"bonus ending")
	for row in g.PANELS[10]: g.select("advance")
	check(g.chapter==11,"post credits")
	g.select("skip")
	var before = g.profile.transfer_code()
	g.change("tour")
	g.select("theatre")
	for i in range(6,12):
		g.select("reel"+str(i))
		check(g.screen=="comic" and g.cinema,"play reel %d"%i)
		g.select("skip")
		check(g.screen=="theatre","gallery return")
	check(g.p.wave==1 and g.p.best==1 and g.profile.transfer_code()==before,"gallery isolation")
	var saved = g.profile.get_script().new()
	saved.load_save()
	check(saved.data.endings==3 and saved.data.route==31 and saved.data.rescues==7,"reload")
	print("TOUR: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)
