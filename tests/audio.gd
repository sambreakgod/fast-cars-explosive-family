extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	if OS.get_environment("FAMILY_TEST")!="isolated" or not OS.get_user_data_dir().contains("family-test"):
		quit(2)
		return
	var game = load("res://game.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var sound = game.sound
	assert(sound.voice_level==0 and sound.music_level>0)
	for i in 15:
		var track = load("res://audio/track%d.ogg"%i)
		assert(track.loop and track.get_length()>25)
	sound.silent_driver = false
	game.start(0)
	sound.music(1,.5)
	assert(sound.alternate.playing)
	for n in 4:
		sound.last_played.clear()
		sound.fx(8)
	assert(sound.pool.filter(func(v): return v.playing).size()==2)
	assert(sound.pool[1].volume_db<sound.pool[0].volume_db)
	game.change("pause")
	game.select("mixer")
	assert(game.mixer_from=="pause")
	game.select("less0")
	game.select("more1")
	game.select("more2")
	assert(sound.radio.playing)
	game.select("sound")
	assert(not sound.radio.playing and not sound.alternate.playing)
	for player in sound.pool: assert(not player.playing)
	game.select("sound")
	game.select("pause")
	game.select("resume")
	assert(game.screen=="drive")
	sound.music(1,.5)
	sound.music(6,.2)
	assert(sound.playing and sound.alternate.playing)
	sound.music(6,.4)
	assert(not sound.playing and sound.alternate.playing)
	var saved = load("res://scripts/profile.gd").new()
	saved.load_save()
	assert(saved.data.music_level==6 and saved.data.fx_level==8 and saved.data.voice_level==1)
	game.select("sound")
	game.queue_free()
	await create_timer(.25).timeout
	print("PASS audio mixer, transitions, loops and save")
	quit()
