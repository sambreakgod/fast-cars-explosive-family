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
	g.start(1)
	var center = Vector2(320,154)
	g.spawn(0,2,154).pos = center
	g.spawn(g.CIV,3,154).pos = center+Vector2(45,0)
	g.impact(center,0)
	check(g.score==300 and g.precision_hits==1 and g.near_misses==1,"safe near miss and precision")
	check(g.cars.size()==1 and g.hp==100,"protected van")
	g.spawn(0,2,154).pos = center
	g.impact(center+Vector2(10,0),0)
	check(g.hp==90 and g.precision_hits==1 and g.near_misses==1,"unsafe shot forfeits skill points")
	g.start(1)
	var sign_pos = g.signs[0].pos
	g.impact(sign_pos,0)
	g.impact(sign_pos,0)
	check(g.score==50 and g.signs[0].broken,"one sign bonus")
	g.begin_wave()
	check(not g.signs[0].broken and g.precision_hits==0,"reset props")
	var initial = g.p.coins
	for i in 12:
		g.spawn(0,2,154).pos = center
		g.impact(center,0)
	check(g.p.coins-initial==49 and g.streak_won,"one streak reward")
	g.penalty(5,center)
	check(g.streak==0 and g.streak_won and g.reaction<0,"reset on escape")
	g.start(1)
	g.pointer(Vector2(338,258),1,true,true)
	g.pointer(Vector2(368,161),2,true,true)
	check(g.dragging==1 and g.held==2 and g.tin==320,"simultaneous touch without snap")
	var drag = InputEventScreenDrag.new()
	drag.index = 1
	drag.position = Vector2(380,261)
	g._input(drag)
	check(g.tin==362 and g.aim==Vector2(368,161),"independent drag")
	for kind in range(10,15):
		g.start(1)
		var boss = g.spawn(kind,2,155)
		boss.turns = 1
		boss.hp = 1
		g.boss_move(boss,1.6)
		check(boss.warn and boss.attack==kind+1,"final warning %d"%kind)
		g.boss_move(boss,1.5)
		match kind:
			10: check(boss.boost>0 and boss.has("return_lane"),"slingshot")
			11: check(g.cars.size()==3 and g.cars[1].variant==3,"air raid")
			12: check(g.cars.size()==2 and g.cars[1].variant==2,"roadblock")
			13: check(g.cars.size()==3 and g.cars[2].kind==7,"twin rods")
			14: check(boss.shield_time>0 and boss.goal!=boss.lane,"grid reboot")
		g.impact(boss.pos-Vector2(0,7),0)
		var age = g.age
		g._process(.04)
		g.fire()
		check(g.knockout>0 and g.age==age and g.shots.is_empty(),"frozen finish %d"%kind)
		for frame in 16: g._process(.08)
		check(g.knockout==0 and g.age>age,"resume %d"%kind)
	print("BETA 5: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)
