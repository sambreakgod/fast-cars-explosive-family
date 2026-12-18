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
	g.select("train")
	var hostile = g.cars[0].pos
	shoot(g.cars[1].pos)
	check(g.lesson==0 and g.hp==100,"practice civilian")
	shoot(hostile)
	check(g.lesson==1,"practice aim")
	shoot(Vector2(320,166))
	check(g.lesson==1,"require heavy ammo")
	g.pick(2)
	shoot(Vector2(320,166))
	check(g.lesson==2 and g.power==100,"heavy pair")
	g.activate()
	check(g.screen=="trained" and g.p.kills==0 and g.p.coins==0 and g.p.cars==0,"practice isolation")
	g.select("rush")
	for i in 5:
		check(g.mode==g.RUSH and g.wave==5+i*10 and g.scheduled==0,"rush order %d"%i)
		for frame in 50: g._process(.05)
		var boss = g.boss_car
		check(boss!=null and boss.kind==10+i,"boss spawned")
		if boss==null: break
		g.boss_move(boss,boss.action-1.2)
		var before = boss.hp
		g.impact(boss.pos,0)
		check(before-boss.hp==3,"precision counter")
		g.boss_move(boss,.9)
		g.impact(boss.pos,0)
		check(boss.warn==0 and boss.stun>0 and g.boss_warning=="","late counter cancels")
		while boss.hp>3: g.impact(boss.pos-Vector2(0,8),0)
		g.boss_move(boss,boss.action-1.0)
		g.impact(boss.pos,0)
		check(g.rush_break and g.knockout>0,"counter knockout")
		for frame in 60: g._process(.05)
		check(g.screen=="clear" and g.victory==(i==4),"rush results")
		if i<4: g.select("next")
	check(g.p.wave==1 and g.p.rush_best==g.score and g.p.scores[0]==0,"separate rush record")
	check(g.task_count(3)==5 and g.task_count(2)==5,"boss prints")
	var coins = g.p.coins
	g.select("claim3")
	g.select("claim3")
	check(g.p.coins==coins+75,"one mission reward")
	g.select("weekly")
	g.precision_hits = 8
	coins = g.p.coins
	g.finish_wave()
	check(g.p.weekly_won and g.p.coins==coins+210,"weekly reward")
	g.select("retry")
	g.precision_hits = 8
	g.finish_wave()
	check(g.p.coins==coins+270,"weekly retry")
	g.select("large")
	g.select("sensitivity")
	g.select("lights")
	var fresh = load("res://scripts/profile.gd").new()
	fresh.load_save()
	check(fresh.data.tasks==8 and fresh.data.cars==31744 and fresh.data.weekly_won,"reloaded claims")
	check(fresh.data.sensitivity==2 and fresh.data.large and not fresh.data.lights,"touch preferences")
	fresh.weekly_reset(fresh.data.week*7+4)
	check(not fresh.data.weekly_won and fresh.data.weekly_best==0,"Monday rollover")
	g.p.best = 51
	g.p.stars.fill(2)
	check(g.profile.suit_count()==7,"Viper unlock")
	g.select("garage")
	g.select("collection")
	g.select("forward")
	check(g.exhibit==11 and g.exhibit_from=="garage","collection navigation")
	print("BETA 6: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)

func shoot(pos):
	g.cooldown = 0
	g.pointer(pos,1,true,true)
	g.pointer(pos,1,false,true)
	g.projectiles(.7)
