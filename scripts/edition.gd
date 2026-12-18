extends "res://scripts/club.gd"

const TRIM = preload("res://art/trim.png")
const PAD_FIRE = 101
const STYLE = ["hair","shades","arm"]
const OPTIONS = [["Classic","Mohawk","Cap"],["Nitro","Solar","Ice"],["Stock","Gold","Toxic"]]
var poster = 0
var pending = null
var transfer_note = ""
var code_field = LineEdit.new()

func _ready():
	super._ready()
	code_field.position = Vector2(68,135)
	code_field.size = Vector2(504,38)
	code_field.placeholder_text = "Paste backup code"
	code_field.max_length = 16000
	code_field.visible = false
	add_child(code_field)

func change(page):
	if page!="backup":
		code_field.release_focus()
		code_field.hide()
	super.change(page)
	if page=="backup":
		code_field.show()
		code_field.text = ""
		pending = null
		transfer_note = ""

func pad_input(e):
	pad_device = e.device
	if e is InputEventJoypadMotion:
		var value = e.axis_value if absf(e.axis_value)>.18 else 0.0
		match e.axis:
			JOY_AXIS_LEFT_X: pad_move = value
			JOY_AXIS_RIGHT_X: stick.x = value
			JOY_AXIS_RIGHT_Y: stick.y = value
			JOY_AXIS_TRIGGER_RIGHT:
				var pressed = value>.45
				if pressed!=trigger_down:
					trigger_down = pressed
					pad_shoot(pressed)
		return null
	if screen=="drive":
		match e.button_index:
			JOY_BUTTON_A:
				pad_shoot(e.pressed)
				return null
			JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER:
				if e.pressed:
					var step = 1 if e.button_index==JOY_BUTTON_RIGHT_SHOULDER else -1
					for n in range(1,9):
						var index = posmod(ammo+n*step,8)
						if stock[index]!=0:
							pick(index)
							break
				return null
			JOY_BUTTON_X:
				if e.pressed: collect(aim)
				return null
			JOY_BUTTON_Y:
				if e.pressed: activate()
				return null
	if not e.pressed: return null
	var mapped = {JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_START:KEY_ESCAPE,
		JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,
		JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN}
	if not mapped.has(e.button_index): return null
	var key = InputEventKey.new()
	key.keycode = mapped[e.button_index]
	key.pressed = true
	return key

func pad_shoot(pressed):
	if screen!="drive": return
	if pressed:
		touch = true
		held = PAD_FIRE
		fire()
	elif held==PAD_FIRE: held = -1

func backup_screen():
	heading("Save transfer")
	if pending!=null:
		label("Replace this device's progress?",320,110,17,YELLOW,true)
		label("Current   /   Wave %02d   /   %d coins"%[p.wave,p.coins],320,152,14,WHITE,true)
		label("Incoming   /   Wave %02d   /   %d coins"%[pending.wave,pending.coins],320,183,14,ICE,true)
		label("The previous save will be kept for undo.",320,218,11,GREY,true)
		button("backup","Cancel",94,265,210,42)
		button("apply_save","Replace",334,265,210,42)
		return
	label("Export here. Paste the code on another device.",320,94,12,ICE,true)
	label("Includes progress and settings. Keep the code private.",320,117,10,WHITE,true)
	button("export_save","Export",59,189,162,38)
	button("paste_save","Paste",238,189,162,38)
	button("check_save","Review",417,189,162,38)
	label(transfer_note,320,258,11,YELLOW,true)
	if FileAccess.file_exists("user://before-import.txt"):
		button("undo_save","Review undo",68,292,210,39)
	button("settings","Back",364,292,210,39)

func review_save(text):
	pending = profile.inspect_code(text)
	if pending==null:
		transfer_note = "Invalid or damaged code. No changes made."
		return
	code_field.hide()
	code_field.release_focus()
	cursor = 0

func transfer(action):
	match action:
		"export_save":
			var code = profile.transfer_code()
			code_field.text = code
			code_field.select_all()
			DisplayServer.clipboard_set(code)
			if OS.has_feature("web"):
				JavaScriptBridge.download_buffer(code.to_utf8_buffer(),"fast-cars-save.txt","text/plain")
				transfer_note = "Save the downloaded code or copy the text above."
			else: transfer_note = "Code copied. Keep a copy in a text file."
		"paste_save":
			var text = DisplayServer.clipboard_get()
			if OS.has_feature("web"):
				text = JavaScriptBridge.eval("window.prompt('Paste your Fast Cars backup code') || ''")
			if text: code_field.text = str(text).strip_edges()
			transfer_note = "Choose Review to verify your code."
		"check_save": review_save(code_field.text)
		"undo_save": review_save(FileAccess.get_file_as_string("user://before-import.txt"))
		"apply_save":
			if profile.restore(pending):
				p = profile.data
				sound.configure(p)
				notices.clear()
				change("backup")
				transfer_note = "Restored. Wave %02d / %d coins"%[p.wave,p.coins]
			else:
				change("backup")
				transfer_note = "Storage error. Restore failed."

func trim(pose,pos,zoom,tint=Color.WHITE):
	if p.paint>=3: return
	for i in 3:
		var part = p[STYLE[i]]
		if part: sprite(TRIM,(i*2+part-1)*8+pose,80,86,pos,zoom,tint)

func wardrobe():
	heading("Custom shop")
	var at = Vector2(151,185)
	var pose = int(clock*3)%2
	halo(at,3.4,Color(PINK,.75))
	sprite(hero_sheet(),hero_index()+pose,80,86,at,2.48)
	trim(pose,at,2.48)
	for i in 3:
		button(STYLE[i],["Hair","Shades","Arm"][i]+" / "+OPTIONS[i][p[STYLE[i]]],270,90+i*47,300,39)
	button("gallery","Art gallery",270,235,300,39)
	button("garage","Back",270,288,300,39)

func gallery():
	var unlocked = p.best>poster*10 or (p.cars & (1<<(10+poster)))
	box(0,0,640,360,INK)
	label("Concept archive   /   %02d"%[poster+1],320,28,17,YELLOW,true)
	if unlocked:
		art_panel(poster)
		label(AREAS[poster],320,252,16,YELLOW,true)
	else:
		sprite(CAST,2,128,104,Vector2(320,134),1.45)
		label("Reach wave %02d to unlock"%[poster*10+1],320,238,14,ICE,true)
	button("artprev","Prev",24,301,133,39)
	button("artnext","Next",163,301,133,39)
	button("hidden","Phantom" if p.secret else "???",302,301,158,39)
	button("wardrobe","Back",466,301,150,39)
	label("Clear six signs in one wave" if not p.secret else "Phantom defeated" if p.phantom else "Secret duel unlocked",320,282,11,ICE,true)

func art_panel(i):
	draw_texture_rect_region(CITY,Rect2(0,40,640,180),Rect2(i*680+18,0,640,180))
	box(0,40,640,180,Color("160c4244"))
	sprite(LANDMARKS,i,100,140,Vector2(520,129),1.22)
	for n in 15:
		box(posmod(n*83+int(clock*45),640),46+n*11,50,1,Color(ICE,.35))
	sprite(CAST,[0,1,3,0,2][i],128,104,Vector2(135,133),1.75)
	sprite(FLEET,10+i,128,56,Vector2(370,154),2.6)
	box(0,40,640,3,PINK)
	box(0,219,640,3,ICE)

func marquee_demo():
	box(0,0,640,360,INK)
	var i = int(idle/4)%5
	art_panel(i)
	var t = fmod(idle,4)
	if t>2.3:
		sprite(BLAST,mini(8,int((t-2.3)*6)),64,64,Vector2(365,139),3)
	label("BreakGod Studios   //   Arcade",320,26,15,YELLOW,true)
	label(AREAS[i],320,264,19,WHITE,true)
	label("Press any button",320,314,16,ICE if int(clock*3)%2 else YELLOW,true)

func studio():
	box(0,0,640,360,INK)
	var t = 1-boot/.72
	var x = minf(320,t*720)
	box(x-178,150,356,3,PINK)
	box(640-x-178,205,356,3,ICE)
	label("BreakGod Studios",x,187,24,YELLOW,true)
