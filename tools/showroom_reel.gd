extends SceneTree
# Staged builds and driving inputs. Traffic, collisions, rendering and audio are live.
func _initialize():
	call_deferred("capture")

func capture():
	if not OS.get_user_data_dir().contains("family-test"):
		quit(2)
		return
	seed(1700)
	var g = load("res://game.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.boot = 0
	g.p.cars = 32767
	g.p.ribbons = 7
	g.p.xp = 425
	g.p.ride = 3
	var shots = {19:"Cover",90:"Custom",174:"Strip",262:"Midnight",369:"Derby",428:"Rewards",522:"Rematch"}
	for frame in 552:
		match frame:
			0: g.change("menu")
			36: g.select("showroom")
			50,61: g.select("respray")
			70: g.select("rim")
			79: g.select("neon")
			87: g.select("aero")
			100: g.select("newer")
			112:
				g.select("sprint")
				g.race.countdown = 0
			210,310:
				g.select("showroom")
				g.p.ride = 7 if frame==210 else 12
				g.select("showroom")
				g.select("course")
				g.select("sprint" if frame==210 else "derby")
				g.race.rng.seed = 777
				g.race.countdown = 0
			403: g.select("paddock")
			446: g.select("revenge4")
			480: g.intro = 0
			492,516:
				if g.boss_car:
					g.aim = g.boss_car.pos
					g.pick(2)
					g.fire()
			530: g.change("menu")
		if g.screen=="race":
			if frame in [144,241,345]: g.race.nitro(g)
			if frame%12==0:
				for car in g.race.traffic:
					if car.z<.99 and car.z>.23:
						g.race.destination = car.lane
						break
		g._process(1.0/24)
		await RenderingServer.frame_post_draw
		if frame in shots:
			var picture = root.get_texture().get_image()
			picture.resize(1920,1080,Image.INTERPOLATE_NEAREST)
			if picture.save_png("res://build/showroom/"+shots[frame]+".png")!=OK:
				quit(1)
				return
	g.p.sound = false
	g.sound.configure(g.p)
	g.queue_free()
	for i in 6: await process_frame
	quit()
