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
	seed(1300)
	var old = g.profile.get_script().new()
	for key in ["lab_used","paint","best_chain","boss_wins","gear","lab_up","midnight","survival_time","survival_best"]: old.data.erase(key)
	old.data.crowns = 15
	var data = g.profile.inspect_code(old.transfer_code())
	check(data!=null and data.gear==0 and data.crowns==15,"1.2 backup")
	g.p.coins = 600
	g.change("lab")
	g.select("research")
	check(g.p.coins==525 and g.p.lab_up[0]==1,"purchase")
	g.select("costume")
	check(g.p.midnight==0,"locked suit")
	for i in 6:
		g.select("sample"+str(i))
		g.select("equip")
		check(g.weapon(i+1)==i+9,"equip slot")
	g.start(g.DAILY)
	check(g.weapon(1)==1,"stock event")
	g.change("lab")
	var code = g.profile.transfer_code()
	g.select("range")
	g.age = 1
	var at = Vector2(320,152)
	for i in 6:
		g.fields.clear()
		g.cars.clear()
		g.shots.clear()
		g.cooldown = 0
		g.aim = at
		g.pick(i+1)
		var car = g.spawn(0,2,152)
		g.spawn(0,3,152)
		g.fire()
		check(g.shots.size()==1 and g.shots[0].id==9+i,"weapon launched")
		g.projectiles(1)
		check(g.stock[i+1]==-1 and g.fields.size()==1,"unlimited")
		var distance = car.pos.distance_to(at)
		g.powers.tick(g,.1)
		match i:
			0,1:
				check(car.pos.distance_to(at)<distance,"gravity")
				g.powers.tick(g,1.3)
				check(g.cars.is_empty(),"detonation")
			2: check(car.dance>g.age,"dance")
			3: check(g.cars.is_empty() and g.fields[0].links.size()==2,"arc chain")
			4: check(car.stun>0 and car.ice_until>g.age,"freeze")
			5:
				check(g.shots.size()==2 and g.shots[0].has("lock"),"homing")
				car.pos.x+=20
				g.projectiles(.6)
				check(g.cars.is_empty(),"rockets landed")
	g.change("pause")
	g.change("lab")
	check(g.profile.transfer_code()==code,"range isolated")
	g.select("survive")
	g.hp = 45
	g.add_drop(at,0)
	g.claim_drop(0)
	check(g.hp==45 and g.turbo>0,"no repair")
	g.age = 59.99
	g._process(.04)
	check(g.powers.minute==1 and g.p.survival_time==60,"minute perk")
	g.change("pause")
	g._process(4)
	check(g.age<61,"pause clock")
	g.select("resume")
	g.age = 120
	g._process(.04)
	g.age = 180
	g._process(.04)
	check(g.powers.minute==3 and g.boss_car!=null,"three minute boss")
	g.points(500)
	g.penalty(45,at)
	check(g.screen=="lost" and g.p.survival_best==500,"one life")
	g.change("lab")
	g.select("costume")
	check(g.p.midnight==32,"reward")
	g.select("survive")
	check(g.powers.minute==0 and g.age==0,"fresh run")
	var saved = g.profile.get_script().new()
	saved.load_save()
	check(saved.data.gear==63 and saved.data.midnight==32 and saved.data.survival_time==180,"persist")
	for slot in range(1,7):
		g.cooldown = 0
		g.pick(slot)
		g.fire()
	check(g.p.lab_used==63 and "Full house" in g.p.awards,"six launches")
	g.change("career")
	g.select("paint")
	check(g.p.paint==1,"Mint unlocked")
	g.start(1)
	for i in 5: g.spawn(0,i)
	g.explode(Vector2(320,140),7)
	check(g.p.best_chain==5 and "Pileup pro" in g.p.awards,"pileup record")
	g.p.boss_wins = 9
	var boss = g.spawn(10,2)
	boss.hp = 1
	g.explode(boss.pos,0)
	g.change("career")
	g.select("paint")
	check(g.p.paint==2 and "Boss breaker" in g.p.awards,"Ember unlocked")
	check(g.profile.inspect_code(g.profile.transfer_code())!=null,"career export")
	print("LAB: %d checks, %d failures"%[checks,failed])
	quit(1 if failed else 0)
