extends SceneTree
# Render a deterministic, staged gameplay reel in an isolated save directory.
var g
const FPS = 24
const OUT = "res://build/reel/"

func _initialize():
	call_deferred("capture")

class ReelGame extends "res://scripts/game.gd":
	func _draw():
		if screen=="cover": title()
		else: super()

	func title():
		draw_texture_rect(TITLE,Rect2(0,0,640,360),false)
		for i in 48:
			box(185+fmod(i*93+clock*22,455),358-fmod(i*49+clock*(30+i),353),2,1,YELLOW)
		label("B R E A K G O D    S T U D I O S",158,61,11,ICE,true)
		draw_texture_rect(LOGO,Rect2(5,74,324,92),false)
		ribbon("Definitive Edition",157,197,14,YELLOW)
		label("FIVE CITIES",129,247,17,WHITE,true)
		label("ONE FAMILY",129,270,17,ICE,true)
		label("NO SPEED LIMIT",129,293,17,PINK,true)

func capture():
	if not OS.get_user_data_dir().contains("family-test"):
		quit(2)
		return
	seed(2002)
	g = ReelGame.new()
	g.add_child(load("res://sound.tscn").instantiate())
	root.add_child(g)
	g.set_process(false)
	g.sound.silent_driver = true
	g.p.cars = 32767
	g.p.kills = 200
	g.p.best = 51
	g.p.up.fill(2)
	g.p.hair = 1
	g.p.shades = 2
	g.p.arm = 1
	for frame in 24*FPS:
		var tick = frame%FPS
		var sec = frame/FPS
		if tick==0:
			match sec:
				0,22: g.change("cover")
				2: g.comic(0)
				4: setup(1)
				8: setup(24)
				12:
					g.exhibit = 10
					g.change("collection")
				13: g.exhibit = 14
				14: g.change("wardrobe")
				15: g.p.hair = 2
				16:
					g.start(1)
					g.wave = 35
					g.begin_wave()
					g.age = 5.1
				18:
					g.boss_car.hp = 4
					g.boss_car.y = 158
					g.remaining = 0
					g.next_civ = INF
					g.cars = [g.boss_car]
				20: setup(43)
		if g.screen=="drive" and g.intro<=0:
			if frame==8*FPS+10: g.power = 100; g.activate()
			if (sec<16 or sec>=18) and g.cooldown<=0 and tick%5==0:
				var c = g.nearest(Vector2(320,245),310)
				if c!=null:
					g.touch = true
					g.aim = c.pos
					if sec in [4,8,20]: g.pick(2)
					g.fire()
		g._process(1.0/FPS)
		await RenderingServer.frame_post_draw
		var image = root.get_texture().get_image()
		if image.save_png(OUT+"%04d.png"%frame)!=OK:
			quit(1)
			return
	print("Rendered 576 frames")
	quit()

func setup(wave):
	g.start(1)
	g.wave = wave
	g.begin_wave()
	g.age = 4
	g.next_spawn = 5
	g.next_civ = 6
	g.banner_time = 0
	g.notices.clear()
	g.spawn(15,5,140)
	for i in 5:
		g.spawn((i+wave)%5,i,108+27*(i%3))
	g.spawn(2,1,188,4)
	g.spawn(0,2,208)
	g.cooldown = .64
