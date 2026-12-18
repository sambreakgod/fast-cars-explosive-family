extends SceneTree

var g
var failures = 0
var checks = 0

func check(ok,description):
	checks+=1
	if not ok:
		failures+=1
		printerr("FAIL ",description)

func _initialize():
	call_deferred("test")

func test():
	if OS.get_environment("FAMILY_TEST")!="isolated" or not OS.get_user_data_dir().contains("family-test"):
		printerr("Use tests/run.sh to isolate save files")
		quit(2)
		return
	seed(1234)
	g = load("res://game.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.start(0)
	check(g.hp==100 and g.wave==1,"initial stats")
	var finger = InputEventScreenTouch.new()
	finger.position = Vector2(320,268)
	finger.pressed = true
	g._input(finger)
	var drag = InputEventScreenDrag.new()
	drag.position = Vector2(450,268)
	g._input(drag)
	check(g.tin==450 and g.shots.is_empty(),"drag without firing")
	finger.pressed = false
	g._input(finger)
	check(g.dragging==-1,"touch release")
	var lead = g.spawn(0,1,164)
	g.touch = true
	g.aim = lead.pos
	check(g.target().y>lead.y,"touch lead")
	g.p.assist = false
	check(g.target()==g.aim,"assist toggle")
	g.p.assist = true
	lead.stun = 3
	check(g.target()==lead.pos,"no lead on stunned cars")
	g.cars.clear()
	g.touch = false
	g.aim = Vector2(300,150)
	g.fire()
	g.fire()
	check(g.shots.size()==1 and g.shots[0].end==g.target(),"target and cooldown")
	var shot = g.shots[0]
	check(g.arc_position(shot,0)==shot.from and g.arc_position(shot,1)==shot.end,"arc endpoints")
	check(g.arc_position(shot,.5).y<shot.from.lerp(shot.end,.5).y,"mid-flight lift")
	g.projectiles(.7)
	check(g.shots.is_empty() and g.effects[0].pos==g.aim,"impact")
	for i in 10:
		g.spawn(0,1,150).pos = Vector2(100+37*i,150)
	g.explode(Vector2(100,150),0)
	check(g.score==100+225+275*2+325*2+375*2+425*3+475*3+525*3+575*3+625*5,"chain multiplier calculation")
	check(g.combo==10 and "Family Reunion" in g.p.awards,"chain award")
	g.spawn(15,2,150)
	g.explode(g.cars[0].pos,0)
	check(g.hp==90 and g.combo==0 and g.hurt,"civilian penalty")
	g.spawn(16,0,227)
	g.explode(g.cars[0].pos,0)
	check(g.hp==65,"walker penalty")
	for i in [0,2,10]:
		g.spawn(i,1,276.99)
		g.traffic(.02)
	check(g.hp==20 and g.boss_lost,"escape penalties")
	g.penalty(25,Vector2.ZERO)
	check(g.screen=="lost","game over")
	g.select("retry")
	check(g.hp==100 and g.screen=="drive","restart")
	g.change("pause")
	g._process(.1)
	check(g.age==0,"pause")
	g.select("resume")
	g.power = 100
	g.activate()
	check(g.frenzy==8 and g.power==0 and g.radius(0)>36,"family power")
	for i in range(1,8):
		g.cars.clear()
		g.shots.clear()
		g.cooldown = 0
		g.stock[i] = 1
		g.pick(i)
		var car = g.spawn(2,1,170)
		g.aim = car.pos
		g.fire()
		check(g.shots.size()==(2 if i==1 else 1) and g.ammo==0 and g.stock[i]==0,"ammo "+str(i))
		g.projectiles(.6)
		if i==3: check(g.shots[0].stick==car,"sticky")
		if i==5: check(car.stun>0,"sonic")
		if i==6: check(g.shots[0].jumps==2,"bounce")
		g.projectiles(.8)
	g.spawn(15)
	g.spawn(0)
	g.explode(Vector2.ZERO,7)
	check(g.cars.size()==1 and g.cars[0].kind==15,"nuclear protects civilians")
	g.p.coins = 500
	g.select("up1")
	var fresh = load("res://scripts/profile.gd").new()
	fresh.load_save()
	check(fresh.data.coins==440 and fresh.data.up[1]==1,"persistent upgrade")
	var corrupt = FileAccess.open(fresh.PATH,FileAccess.WRITE)
	corrupt.store_string("{broken")
	corrupt.close()
	var recovered = load("res://scripts/profile.gd").new()
	recovered.load_save()
	check(recovered.data.wave==1 and recovered.data.coins==0,"corrupt save")
	g.start(0)
	for i in range(1,51):
		g.wave = i
		g.begin_wave()
		var bosses = 0
		# Isolate the schedule from civilian penalties tested above.
		g.next_civ = INF
		g.next_walk = INF
		for frame in 1200:
			g._process(.05)
			for car in g.cars.duplicate():
				if not g.hostile(car): continue
				if car.boss:
					bosses+=1
					if car.time<6: continue
				for hit in 12:
					if car not in g.cars: break
					g.explode(car.pos-Vector2(0,6),3)
			if g.screen!="drive": break
		if i==50 and g.screen=="comic": g.select("skip")
		check(g.screen==("win" if i==50 else "clear"),"wave finish "+str(i))
		check((i%5==0)==(bosses>0),"boss schedule "+str(i))
		check(g.age>=45 and g.age<60,"wave timing "+str(i))
		if g.screen=="lost": break
	check(g.p.best==51 and g.p.wave==1 and "Artificial Idiocy" in g.p.awards,"campaign complete")
	for i in range(1,5):
		g.start(i)
		check(g.mode==i and (g.stock[0]>0)==(i==3),"mode "+str(i))
	g.start(1)
	var boss = g.spawn(10,2,130)
	g.boss_move(boss,1.6)
	var warning = g.boss_warning
	g.announce("Interrupt")
	check(g.boss_car==boss and warning!="" and g.boss_warning==warning,"warning survives banner")
	g.boss_move(boss,1.6)
	check(g.boss_warning=="" and boss.boost>0,"telegraph before boost")
	for hit in 10: g.explode(boss.pos,0)
	check(g.boss_car==null and boss not in g.cars,"boss bar clears on defeat")
	g.start(1)
	var then = Time.get_ticks_usec()
	for i in 60:
		g.spawn(0,i%6,90+16*(i/6))
	g.explode(Vector2(320,160),7)
	check(g.cars.is_empty() and g.combo==60 and g.effects.size()>=120,"mass impact")
	print("60-car simulation in microseconds: ",Time.get_ticks_usec()-then)
	for i in 100: g._process(.016)
	check(g.effects.is_empty(),"impact cleanup")
	g.profile.save()
	print("FAMILY TEST: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)
