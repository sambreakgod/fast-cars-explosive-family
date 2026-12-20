extends SceneTree
# Staged traffic and deterministic button presses, with the in-game mixer.
func _initialize():
	call_deferred("capture")

func capture():
	if not OS.get_user_data_dir().contains("family-test"):
		quit(2)
		return
	seed(1600)
	var g = load("res://game.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.boot = 0
	g.p.voice_level = 5
	g.p.route = 31
	g.p.best = 51
	g.p.up.fill(2)
	g.sound.configure(g.p)
	var shots = {33:"Cover",91:"Backup",147:"Miami",210:"Sandstorm",285:"MotorHell",358:"Pursuit",414:"FinalBoss",510:"Results",540:"Stats"}
	for frame in 576:
		match frame:
			0: g.change("menu")
			45: g.select("story")
			65: g.select("advance")
			80: g.select("advance")
			106: g.select("supply2")
			120,192,264,336:
				var city = (frame-120)/72
				if city==3: g.start(g.PURSUIT)
				else: g.start(g.TOUR,4+10*city)
				g.p.markers = city==1
				g.escort_sent = true
				g.age = 10.1
				g.next_spawn = 16
				g.next_civ = 16
				g.next_walk = 16
				g.tin = 128 if city%2 else 491
				g.pick([2,1,6,2][city])
				for lane in 6:
					g.spawn([0,1,2,0,0,7][lane],lane,113+16*((lane+city)%4))
				g.spawn(g.CIV,5,201)
			408:
				g.start(0,50)
				g.boss_pending = false
				g.next_spawn = 10
				g.remaining = 0
				g.next_civ = 10
				var boss = g.spawn(14,2,158)
				boss.hp = 1
				g.banner_time = 0
				g.touch = true
				g.aim = boss.pos
			424: g.fire()
			516:
				assert(g.screen=="clear")
				g.select("report")
			550: g.change("menu")
		if frame>=120 and frame<408 and (frame-120)%72 in [7,32,55]:
			var c = g.nearest(Vector2(320,165),300)
			if c!=null:
				g.aim = c.pos
				g.touch = true
				g.fire()
		g._process(1.0/24)
		await RenderingServer.frame_post_draw
		if frame in shots:
			var picture = root.get_texture().get_image()
			picture.resize(1920,1080,Image.INTERPOLATE_NEAREST)
			if picture.save_png("res://build/definitive/"+shots[frame]+".png")!=OK:
				quit(1)
				return
	g.p.sound = false
	g.sound.configure(g.p)
	g.queue_free()
	for i in 6: await process_frame
	quit()
