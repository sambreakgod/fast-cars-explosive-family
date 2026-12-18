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
	var file = FileAccess.open("user://family-v1.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"version":1,"wave":13,"best":13,"outfit":2,"coins":125,"clean":true}))
	file.close()
	seed(1946)
	g = load("res://game.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	check(g.p.stars.size()==50 and g.p.stars[11]==1 and g.p.stars[12]==0,"legacy star migration")
	check(g.p.outfit==2 and g.p.coins==125,"legacy equipment")
	g.select("map")
	check(g.district==1,"map opens at checkpoint")
	g.select("city4")
	g.select("wave41")
	check(g.screen=="map" and g.district==4,"locked city preview")
	g.select("city0")
	g.select("wave5")
	check(g.wave==5 and g.replay,"boss replay")
	g.age = 5.1
	g._process(.02)
	check(g.intro>0 and g.boss_car==null,"boss introduction")
	g.fire()
	check(g.shots.is_empty(),"no fire in cutscene")
	g._process(.05)
	check(g.age==5.1,"intro pauses traffic")
	g.select("retry")
	check(g.replay and g.wave==5 and g.intro==0,"replay retry")
	g.finish_wave()
	check(g.p.wave==13 and g.p.best==13 and g.p.stars[4]==3,"replay protects checkpoint")
	g.start(0,5)
	g.hurt = true
	g.escaped = true
	g.finish_wave()
	check(g.rating==1 and g.p.stars[4]==3,"star high water mark")
	g.select("story")
	check(g.wave==13 and not g.replay,"resume campaign")
	g.escaped = true
	g.finish_wave()
	check(g.p.wave==14 and g.p.stars[12]==2,"two star progression")
	g.select("garage")
	g.select("up2")
	check(g.p.up[2]==1 and g.coins_gained==45,"shop leaves tally intact")
	g.select("outfit")
	check(g.p.outfit==0,"suit gates")
	g.select("lite")
	var fresh = load("res://scripts/profile.gd").new()
	fresh.load_save()
	check(fresh.data.stars[4]==3 and fresh.data.lite,"persistent ratings and effects")
	g.start(1)
	g.hp = 72
	var pos = Vector2(230,160)
	g.add_drop(pos,0)
	g.pointer(pos,1,true,true)
	check(g.hp==84 and g.shots.is_empty() and g.drops.is_empty(),"repair tap consumes input")
	g.add_drop(Vector2(g.tin,224),1)
	g.update_extras(1.1)
	check(g.turbo>0 and g.drops.is_empty(),"bridge auto catch")
	g.fire()
	check(g.cooldown<.5,"turbo firing")
	g.update_extras(6.1)
	g.fire()
	check(g.turbo<=0,"turbo expires")
	var old = g.stock[3]
	g.add_drop(pos,4)
	g.collect(pos)
	check(g.stock[3]==old+1,"ammo refill")
	g.add_drop(pos,1)
	g.update_extras(7)
	check(g.drops.is_empty() and g.turbo<=0,"missed crate expires")
	g.notices.clear()
	g.profile.award(1)
	g.profile.award(1)
	check(g.notices.size()==1,"achievement queues once")
	for kind in range(10,15):
		g.start(1)
		var boss = g.spawn(kind,2,155)
		g.boss_move(boss,1.6)
		var first = boss.attack
		check(first==kind-10 and boss.warn,"boss telegraph %d"%kind)
		boss.hp = boss.maxhp*.55
		g.boss_move(boss,1.5)
		check(boss.phase==1 and boss.attack==first and boss.warn==0,"attack stays telegraphed %d"%kind)
		if kind==12: check(boss.shield,"armour active")
		if kind in [11,13]: check(g.cars.size()==3,"escorts")
		if kind==14:
			g.boss_move(boss,boss.action-1)
			check(boss.attack==5,"drone attack")
			g.boss_move(boss,1.1)
		boss.hp = boss.maxhp*.2
		g.boss_move(boss,boss.action-1)
		check(boss.phase==2 and boss.attack!=first,"final phase %d"%kind)
		g.boss_move(boss,1.1)
		check(boss.warn==0,"attack complete %d"%kind)
	g.start(1)
	for i in 12: g.spawn(0,i%6)
	g.explode(pos,7)
	check(g.wrecks.size()==3 and g.drops.size()==2,"reduced effects and drop cadence")
	g.update_extras(1.35)
	check(g.wrecks.is_empty(),"wreck cleanup")
	print("BETA 3: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)
