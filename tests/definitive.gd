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
	old.data.erase("markers")
	old.data.erase("guard")
	var saved = g.profile.inspect_code(old.transfer_code())
	check(saved!=null and not saved.guard and not saved.markers,"1.5 migration")
	g.select("guard")
	g.select("markers")
	old.load_save()
	check(old.data.guard and old.data.markers,"accessibility reload")
	for choice in [2,4]:
		g.select("story")
		g.select("advance")
		g.select("advance")
		g.select("supply"+str(choice))
		g.select("advance")
		check(g.screen=="drive" and g.stock[choice]==(3 if choice==2 else 4),"backup")
	g.start(0)
	check(g.stock[4]==3,"no free repeat")
	var van = g.spawn(g.CIV,2,143)
	g.pick(2)
	g.touch = true
	g.aim = van.pos
	g.fire()
	check(g.stock[2]==2 and g.shots.is_empty() and g.cooldown==0 and g.card.shots==0,"guard")
	g.cars.clear()
	g.aim = Vector2(g.lane_x(2,85),85)
	g.fire()
	check(g.card.shots==1 and g.shots.size()==1 and g.stock[2]==1,"safe launch")
	check(g.safe_entry(2,84)!=2,"entry lane")
	g.projectiles(1)
	g.change("pause")
	g.select("report")
	var snapshot = g.card.snapshot()
	g._process(.08)
	check(g.screen=="report" and snapshot==g.card.snapshot(),"pause stats")
	g.select("return_card")
	check(g.screen=="pause","return")
	g.select("resume")
	for i in 3:
		var c = g.spawn(0,3,154)
		g.impact(c.pos,0)
	check(g.card.grade(true)=="S+" and g.card.precision==3,"perfect")
	g.finish_wave()
	check(g.card.clears==1 and g.card.peak==3,"run totals")
	g.select("next")
	check(g.card.grade(true)=="S" and g.card.current().kills==0,"wave reset")
	g.spawn(0,2,278)
	g.traffic(.01)
	check(g.card.grade(true)=="A" and g.card.misses==1,"escape")
	g.card.misses+=1
	check(g.card.grade(true)=="B","two faults")
	g.card.misses-=1
	g.impact(g.spawn(g.CIV,0,150).pos,0)
	check(g.card.grade(true)=="C" and g.card.civilians==1,"civilian")
	g.penalty(150,Vector2(320,170))
	check(g.card.grade(false)=="D" and g.screen=="lost","loss")
	g.select("retry")
	check(g.card.shots==0 and g.card.kills==0 and g.card.clears==0,"retry reset")
	for index in [0,1,2,2,1,0]: g.dial(index)
	check(g.disco and g.moon,"secret codes")
	check(g.price(0)==60,"first price")
	g.p.up[0] = 3
	check(g.price(0)==220,"middle price")
	g.start(g.DUO)
	g.patrol.keyboard = true
	g.patrol.tick(g,.1)
	check(g.card.assists==1,"co-op")
	print("EDITION: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)
