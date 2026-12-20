extends SceneTree

# Play the initial ten waves using the normal touch input and simulation.
# Keep all civilian traffic and cooldowns. No direct hits or inventory edits.
func _initialize():
	call_deferred("run")

func run():
	if not OS.get_user_data_dir().contains("family-test") or OS.get_environment("FAMILY_TEST")!="isolated":
		quit(2)
		return
	var game = load("res://game.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	seed(2002)
	game.event_rng.seed = 1700
	var extended = OS.get_environment("FAMILY_CAMPAIGN")=="1"
	var tour = OS.get_environment("FAMILY_TOUR")=="1"
	if extended: game.p.up.fill(3)
	if tour:
		game.tour_play(1)
	else: game.start(0)
	var end = 30 if tour else 50
	var warned = false
	var paired = false
	var saw_combo = false
	for wave in range(1,end+1 if extended else 11):
		if wave>1: game.select("next")
		if game.screen=="comic": game.select("skip")
		for tick in 3600:
			game._process(1.0/60)
			if game.screen!="drive": break
			if game.boss_car!=null and game.boss_car.warn: warned = true
			if game.combo_time>0: saw_combo = true
			if game.power>=100: game.activate()
			if tick%(6 if extended else 12) or game.cooldown>0: continue
			var priority = null
			for car in game.cars:
				if not game.hostile(car): continue
				if extended:
					if car.shield: continue
					game.aim = car.pos
					game.touch = true
					if game.civilian_risk(game.target(),0): continue
				elif game.cars.any(func(c):return c.kind>=game.CIV and c.pos.distance_to(car.pos)<52): continue
				if priority==null or car.y>priority.y: priority = car
			if priority==null: continue
			if game.cars.any(func(c):return c!=priority and game.hostile(c) and c.pos.distance_to(priority.pos)<48):
				paired = true
			if extended and priority.hp>1 and game.stock[2]:
				game.aim = priority.pos
				if not game.civilian_risk(game.target(),2): game.pick(2)
			game.pointer(priority.pos,1,true,true)
			game.pointer(priority.pos,1,false,true)
		print("Coins %d (+%d) "%[game.p.coins,game.coins_gained],"Wave %d, %.1fs, %d city, %d score, escapes %s, civilians hit %s"%[wave,game.age,game.hp,game.score,game.escaped,game.hurt])
		if wave==end and game.screen=="comic": game.select("skip")
		if game.wave!=wave or game.screen!=("win" if wave==end else "clear") or game.boss_car!=null:
			quit(1)
			return
	if not (warned and paired and saw_combo):
		printerr("Expected a boss warning, paired traffic and combo")
		quit(1)
		return
	print("PASS tour" if tour else "PASS campaign" if extended else "PASS opening ten waves")
	quit()
