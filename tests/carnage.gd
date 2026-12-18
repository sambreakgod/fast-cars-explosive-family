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
	old.data.erase("crowns")
	old.data.erase("arena_best")
	old.data.street_best = [111,222]
	var restored = g.profile.inspect_code(old.transfer_code())
	check(restored!=null and restored.crowns==0 and restored.street_best[1]==222,"1.1 backup")
	g.change("arena")
	g.select("titan3")
	check(g.screen=="arena","secret locked")
	g.start(1)
	var pos = g.spans[0].pos
	var center = pos+Vector2(87,36)
	g.spawn(2,0,190).pos = center
	g.spawn(g.CIV,0,190).pos = center
	g.impact(pos,0)
	g.age = .44
	g.collapse()
	check(g.cars.size()==2 and not g.spans[0].landed,"delay")
	g.age = .46
	g.collapse()
	check(g.cars.size()==1 and g.cars[0].kind==g.CIV and g.hp==100,"collapse spares civilians")
	var score = g.score
	g.collapse()
	check(g.score==score and g.spans[0].landed,"one use")
	for i in 60: g.reel.tick(g,.051)
	check(g.reel.history.size()==22 and g.reel.clip.size()<=40,"bounded history")
	g.change("pause")
	g.select("watch")
	var live = g.reel.snapshot(g,false)
	g.reel.display(g,g.reel.clip[0])
	g.reel.display(g,live)
	g._process(1)
	check(g.screen=="highlight" and g.age==.46 and g.score==score and g.cars.size()==1,"read-only")
	g.select("leave_clip")
	check(g.screen=="pause","return to pause")
	for i in 4:
		g.change("arena")
		g.select("titan"+str(i))
		check(g.screen=="drive" and g.reel.clip.is_empty(),"fresh fight")
		for frame in 44: g._process(.05)
		var c = g.boss_car
		check(c!=null and c.rig==i,"arrival")
		c.hp-=5
		c.action = 1.45
		g.boss_move(c,.05)
		check(c.warn and c.attack==16+i and g.boss_warning!="","telegraph")
		c.action = .01
		g.boss_move(c,.02)
		match i:
			0: check(g.cars.any(func(car):return car.variant==4),"tanker")
			1: check(c.hp==c.maxhp-1,"repair")
			2: check(g.cars.any(func(car):return car.get("ghost",false)),"resurrection")
			3: check(c.has("return_lane") and c.boost>0,"swerve")
		for shot in 10:
			if not g.boss_car: break
			g.impact(c.pos,2)
		check(g.knockout>0 and g.reel.weight==100,"boss highlight")
		g.impact(Vector2(320,130),7)
		for frame in 65: g._process(.05)
		check(g.screen=="clear" and (g.p.crowns & (1<<i))!=0,"duel win")
		g.select("watch")
		g.select("leave_clip")
		check(g.screen=="clear","return to results")
	var saved = g.profile.get_script().new()
	saved.load_save()
	check(saved.data.crowns==15 and saved.data.arena_best>0 and saved.data.wave==1,"persistent medals")
	print("CARNAGE: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)
