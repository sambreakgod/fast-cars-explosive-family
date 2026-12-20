extends RefCounted

# A patrol lasts one wave. Seats are assigned whenever play resumes.
var driver = -1
var gunner = -1
var mark = Vector2(460,175)
var stick = Vector2.ZERO
var trigger = false
var button = false
var keyboard = false
var delay = 0.0
var helicopter = Vector2(460,68)
var blocks = []
var next_block = 3.0
var next_chase = 0.0
var count = 0

func seats(devices):
	driver = devices[0] if devices.size()>1 else -1
	gunner = devices.back() if devices.size() else -1
	reset_inputs()

func reset_inputs():
	trigger = false
	button = false
	keyboard = false
	stick = Vector2.ZERO

func begin():
	reset_inputs()
	next_block = 3.0
	next_chase = 0
	count = 0
	blocks.clear()
	delay = 0
	mark = Vector2(460,175)
	helicopter = Vector2(460,68)

func pad(e):
	if e is InputEventJoypadMotion:
		var value = e.axis_value if absf(e.axis_value)>.18 else 0.0
		match e.axis:
			JOY_AXIS_RIGHT_X: stick.x = value
			JOY_AXIS_RIGHT_Y: stick.y = value
			JOY_AXIS_TRIGGER_RIGHT: trigger = value>.45
	elif e.button_index==JOY_BUTTON_A: button = e.pressed

func intercept(g,car):
	if not g.hostile(car) or car.boss: return
	for block in blocks:
		if block.life<=0 or block.warn>0: continue
		if absf(car.lane-block.lane)<.52 and car.y>=197 and car.y<=205:
			block.life = 0
			car.stun = 2.2
			car.boost = 0
			g.pop(car.pos,"Blocked!")
			g.sound.fx(11,.84)
			break

func tick(g,dt):
	delay = maxf(0,delay-dt)
	for b in blocks:
		b.warn-=dt
		b.life-=dt
	blocks = blocks.filter(func(b): return b.life>0)
	if g.age>=next_block and not g.ending:
		next_block = g.age+6
		var lane = randi_range(0,5)
		for c in g.cars:
			if g.hostile(c) and not c.boss and c.y<166:
				lane = roundi(c.goal)
				if c.get("wanted",false): break
		blocks.append({"lane":lane,"warn":1.05,"life":5.7})
	if g.mode==g.DUO:
		var keys = Vector2(
			int(Input.is_key_pressed(KEY_L))-int(Input.is_key_pressed(KEY_J)),
			int(Input.is_key_pressed(KEY_K))-int(Input.is_key_pressed(KEY_I)))
		mark = (mark+(keys+stick).limit_length()*dt*295).clamp(Vector2(8,80),Vector2(632,282))
		if (keyboard or button or trigger) and delay<=0 and not g.ending:
			g.card.assists+=1
			g.shots.append({"from":helicopter,"end":mark,"life":0.0,"time":.23,"id":0,"stick":null,"jumps":0,"air":true})
			delay = .8 if g.frenzy<=0 else .4
			g.sound.fx(0,1.28)
	else:
		mark = Vector2(320+240*sin(g.age*.76),192)
		for c in g.cars:
			if c.get("wanted",false):
				mark = c.pos
				break
	helicopter.x = move_toward(helicopter.x,clampf(mark.x,32,608),dt*204)
	helicopter.y = 68+sin(g.age*3)*2
