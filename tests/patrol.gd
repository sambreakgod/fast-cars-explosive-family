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
	old.data.erase("street_best")
	old.data.coins = 234
	var migrated = g.profile.inspect_code(old.transfer_code())
	check(migrated!=null and migrated.coins==234 and migrated.street_best==[0,0],"RC1 migration")
	g.select("duo")
	var patrol = g.patrol
	patrol.seats([3])
	check(patrol.driver==-1 and patrol.gunner==3,"mouse and controller")
	patrol.seats([2,3])
	var axis = InputEventJoypadMotion.new()
	axis.axis = JOY_AXIS_RIGHT_X
	axis.device = 3
	axis.axis_value = -1
	g._input(axis)
	g._process(.05)
	check(g.aim.x==180 and patrol.mark.x<460,"independent sticks")
	for device in [2,3]:
		axis.device = device
		axis.axis = JOY_AXIS_TRIGGER_RIGHT
		axis.axis_value = 1
		g._input(axis)
	g._process(.05)
	check(g.shots.size()==2 and g.shots[0].end!=g.shots[1].end,"two simultaneous launches")
	check(g.cooldown>0 and patrol.delay>0,"separate cooldowns")
	g.pad_connection(3,false)
	check(g.screen=="pause" and not patrol.trigger and g.held==-1,"gunner disconnect")
	g.select("resume")
	check(g.screen=="drive" and patrol.stick==Vector2.ZERO,"resume")
	g.select("retry")
	g.age = .5
	g.traffic(.01)
	var runner = g.cars[0]
	check(runner.get("wanted",false) and runner.hp==2,"pursuit spawn")
	g.explode(runner.pos,2)
	check(g.score>=600 and patrol.count==1 and g.best_score()==g.score,"bounty")
	g.profile.save()
	old = g.profile.get_script().new()
	old.load_save()
	check(old.data.street_best==[0,g.score],"co-op record survives reload")
	g.select("pursuit")
	check(g.best_score()==0 and g.p.wave==1,"independent records")
	var car = g.spawn(0,2,200)
	var civ = g.spawn(g.CIV,2,200)
	g.age = 3
	patrol.tick(g,.01)
	patrol.blocks[0].lane = 2
	patrol.intercept(g,car)
	check(car.stun==0,"warning before impact")
	patrol.tick(g,1.1)
	patrol.intercept(g,civ)
	check(civ.stun==0 and patrol.blocks[0].life>0,"civilian passes")
	patrol.intercept(g,car)
	check(car.stun>2 and patrol.blocks[0].life==0,"one-use stun")
	g.select("duo")
	patrol.keyboard = true
	var safe = g.spawn(g.CIV,3,170)
	patrol.mark = safe.pos
	var city = g.hp
	patrol.tick(g,.02)
	g.projectiles(.24)
	check(g.hp==city-10,"air support respects civilians")
	g.finish_wave()
	g.select("next")
	check(g.mode==g.DUO and g.wave==2 and not patrol.keyboard,"co-op progression")
	g.start(1)
	check(not g.street() and g.best_score()==0,"solo isolation")
	check(load("res://audio/track8.ogg").loop,"patrol loop")
	print("PATROL: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)
