extends SceneTree

# Run with a real display or Xvfb. Include drawing, replay capture and cleanup.
func _initialize():
	call_deferred("run")

func run():
	if DisplayServer.get_name()=="headless" or not OS.get_user_data_dir().contains("family-test") or OS.get_environment("FAMILY_TEST")!="isolated":
		quit(2)
		return
	var g = load("res://game.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	g.sound.silent_driver = true
	for reduced in [false,true]:
		g.p.lite = reduced
		var times = []
		for trial in 4:
			g.start(1)
			g.next_spawn = INF
			for n in 60: g.spawn(0,n%6,90+16*(n/6))
			await RenderingServer.frame_post_draw
			var last = Time.get_ticks_usec()
			g.explode(Vector2(320,160),7)
			assert(g.cars.is_empty() and g.combo==60)
			for frame in 100:
				g._process(1.0/60)
				await RenderingServer.frame_post_draw
				var now = Time.get_ticks_usec()
				if trial>0: times.append((now-last)/1000.0)
				last = now
			assert(g.effects.is_empty() and g.wrecks.is_empty())
		times.sort()
		print("Reduced %s / 300 frames / median %.2f ms / p95 %.2f ms / max %.2f ms"%[reduced,times[150],times[284],times.back()])
	g.queue_free()
	await process_frame
	await process_frame
	quit()
