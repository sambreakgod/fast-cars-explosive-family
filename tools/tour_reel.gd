extends SceneTree
# Staged, deterministic gameplay for the World Tour preview.
func _initialize():
	call_deferred("capture")

func capture():
	if not OS.get_user_data_dir().contains("family-test"):
		quit(2)
		return
	seed(1400)
	var g = load("res://game.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.sound.silent_driver = true
	g.p.route = 31
	g.p.up.fill(2)
	g.boot = 0
	for frame in 288:
		var local = frame%80
		var city = frame/80
		if frame<240:
			if local==0:
				g.start(g.TOUR,city*10+4)
				g.comic(6+city)
				g.panel = city%2
			if local==23:
				g.select("skip")
				g.age = 10.2
				g.next_spawn = 14
				g.next_civ = 17
				g.next_walk = 16
				g.escort_sent = true
				g.banner_time = 0
				for lane in 6:
					g.spawn([0,1,2,3,7,4][lane],lane,115+22*((lane+city)%4))
			if local>=28 and g.cooldown<=0:
				var car = g.nearest(Vector2(320,200),300)
				if car!=null:
					g.aim = car.pos
					g.touch = true
					g.pick(2)
					g.fire()
		elif frame==240: g.change("menu")
		g._process(1.0/24)
		await RenderingServer.frame_post_draw
		var path = "res://build/tour/%04d.png"%frame
		if root.get_texture().get_image().save_png(path)!=OK:
			quit(1)
			return
	quit()
