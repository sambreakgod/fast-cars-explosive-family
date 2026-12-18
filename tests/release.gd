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
	g.p.coins = 412
	g.p.hair = 1
	g.p.cars = 17
	g.p.up[3] = 2
	var code = g.profile.transfer_code()
	g.p.coins = 37
	g.change("backup")
	g.review_save(code+"a")
	check(g.pending==null and g.p.coins==37,"damaged code rejected")
	g.review_save(code)
	check(g.pending!=null and g.p.coins==37,"non-destructive review")
	g.select("apply_save")
	check(g.p.coins==412 and g.p.up[3]==2,"confirmed restore")
	var other = load("res://scripts/profile.gd").new()
	other.load_save()
	check(other.data.coins==412 and other.data.hair==1,"restore persists")
	g.select("undo_save")
	g.select("apply_save")
	check(g.p.coins==37,"undo")
	g.start(1)
	axis(JOY_AXIS_LEFT_X,1)
	axis(JOY_AXIS_RIGHT_Y,-1)
	g._process(.05)
	check(g.tin>320 and g.aim.y<180,"dual sticks")
	button(JOY_BUTTON_RIGHT_SHOULDER)
	check(g.ammo==1,"change ammo")
	axis(JOY_AXIS_TRIGGER_RIGHT,.9)
	check(g.shots.size()==2 and g.held==g.PAD_FIRE,"trigger launches")
	axis(JOY_AXIS_TRIGGER_RIGHT,0)
	check(g.held==-1,"trigger release")
	g.power = 100
	button(JOY_BUTTON_Y)
	check(g.frenzy>0,"special")
	button(JOY_BUTTON_START)
	check(g.screen=="pause","pause")
	button(JOY_BUTTON_B)
	check(g.screen=="drive","resume")
	g.pad_connection(0,false)
	check(g.screen=="pause" and g.stick==Vector2.ZERO,"disconnect")
	g.start(1)
	var tanker = g.spawn(2,1,155,4)
	var neighbor = g.spawn(2,2,155)
	neighbor.pos = tanker.pos+Vector2(84,0)
	g.explode(tanker.pos,2)
	check(g.cars.is_empty(),"tanker blast reaches armour")
	for post in g.signs: g.impact(post.pos,0)
	check(g.p.secret,"six signs")
	g.select("hidden")
	g.intro_played = true
	g.age = 5.2
	g.traffic(.02)
	check(g.boss_car!=null and g.boss_car.variant==5,"Phantom duel")
	g.start(1)
	g.remaining = 0
	for i in 3: g.spawn(0,2,145)
	g.explode(g.cars[0].pos,0)
	g._process(.06)
	check(g.slow_finish>0 and g.age<.03,"slow finish")
	g.change("menu")
	g._process(25)
	button(JOY_BUTTON_A)
	check(g.idle==0 and g.screen=="menu","wake attract mode")
	print("RC: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)

func axis(which,value):
	var e = InputEventJoypadMotion.new()
	e.axis = which
	e.axis_value = value
	g._input(e)

func button(which):
	var e = InputEventJoypadButton.new()
	e.button_index = which
	e.pressed = true
	g._input(e)
