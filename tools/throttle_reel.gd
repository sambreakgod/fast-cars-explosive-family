extends SceneTree
# Staged wave layouts, rendered with Godot's movie writer and live game mixer.
func _initialize():
	call_deferred("capture")

func capture():
	if not OS.get_user_data_dir().contains("family-test"):
		quit(2)
		return
	seed(1500)
	var g = load("res://game.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.boot = 0
	g.p.voice_level = 6
	g.sound.configure(g.p)
	g.p.route = 31
	g.p.duels = 3
	g.p.paint = 3
	g.p.boost = 60
	g.change("lab")
	g.select("bank")
	for frame in 360:
		if frame<60:
			if frame%15==0: g.select("sample"+str(2+frame/15))
		else:
			var scene = (frame-60)/75
			var tick = (frame-60)%75
			if tick==0:
				g.start(g.TOUR,4+10*(scene%3))
				g.escort_sent = true
				g.age = 10.1
				g.next_spawn = 16
				g.next_civ = 16
				g.next_walk = 16
				g.tin = 128 if scene%2 else 493
				g.aim = Vector2(280,160)
				g.pick(scene+3)
				g.sound.radio.stop()
				for lane in 6:
					g.spawn([0,1,2,0,0,7][lane],lane,113+16*((lane+scene)%4))
			if tick in [4,34,56]:
				var c = g.nearest(Vector2(320,165),300)
				if c!=null:
					g.aim = c.pos
					g.touch = true
					g.fire()
		g._process(1.0/24)
		await RenderingServer.frame_post_draw
	g.p.sound = false
	g.sound.configure(g.p)
	g.queue_free()
	for i in 6: await process_frame
	quit()
