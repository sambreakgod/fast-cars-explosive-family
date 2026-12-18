extends "res://scripts/edition.gd"

func street_menu():
	heading("Street Wars")
	var pads = Input.get_connected_joypads()
	label("Axel + Clutch   /   500 pts per rival",320,82,14,YELLOW,true)
	label("Police barriers stun one rival. Civilians pass safely.",320,103,11,WHITE,true)
	for i in 2:
		var x = 55+i*277
		button("duo" if i else "pursuit","Local co-op" if i else "Solo pursuit",x,130,253,43)
		label("Best  %08d"%p.street_best[i],x+126,195,12,ICE,true)
	label("P1   /   Tin on the bridge     +     P2   /   Air support",320,227,12,YELLOW,true)
	var setup = "P1 mouse   /   P2 aim I J K L and hold U to fire"
	if pads.size()==1: setup = "P1 mouse   /   P2 controller"
	elif pads.size()>1: setup = "P1 first controller   /   P2 last controller"
	label(setup,320,250,12,WHITE,true)
	label("Controllers   /   Right stick to aim, RT or A to fire",320,271,11,ICE,true)
	button("menu","Back",210,301,220,39)

func patrol_sky():
	var at = patrol.helicopter
	var dest = patrol.mark
	if p.lights and not p.lite:
		draw_colored_polygon([at+Vector2(8,5),dest-Vector2(20,0),dest+Vector2(20,0)],Color(ICE,.12))
	sprite(CHOPPER,int(age*17)%4,56,24,at)
	var light = PINK if int(age*4)%2 else ICE
	box(at.x+3,at.y-7,5,3,light)
	if not p.lite: halo(at+Vector2(5,-6),.48,Color(light,.7))
	for block in patrol.blocks:
		if block.life<=0: continue
		var x = round(lane_x(block.lane,200))
		if block.warn>0:
			label("Police",x,209,10,YELLOW,true)
			box(x-26,211,52*(1-block.warn/1.05),2,YELLOW)
			continue
		for side in [-1,1]:
			box(x+side*21-3,191,6,16,INK)
			box(x+side*21-6,205,12,3,INK)
			box(x+side*21-2,191,4,4,light if side==1 else ICE)
		box(x-28,195,56,9,INK)
		box(x-26,196,52,6,WHITE)
		for i in 6:
			for y in 6: box(x-22+i*8-y/2,196+y,4,1,PINK)

func patrol_overlay(primary):
	for car in cars:
		if car.get("wanted",false):
			var pos = car.pos
			box(pos.x-27,pos.y-44,54,13,INK)
			label(DRIVERS[car.driver] if car.has("driver") else "Wanted",pos.x,pos.y-34,10,YELLOW,true)
	if mode!=DUO: return
	var dest = patrol.mark
	var danger = civilian_risk(dest,0,.23)
	var color = PINK if danger else ICE
	draw_arc(dest,11,0,TAU,20,INK,4)
	draw_arc(dest,11,0,TAU,20,color,2)
	for side in [-1,1]:
		box(dest.x+side*14-3,dest.y-1,7,2,color)
		box(dest.x-1,dest.y+side*14-3,2,7,color)
	if patrol.delay>0: draw_arc(dest,8,-PI/2,-PI/2+TAU*patrol.delay/.8,22,WHITE,2)
	seat_label("P1",primary+Vector2(-23,-15),YELLOW)
	seat_label("Risk!" if danger else "P2",dest+Vector2(24,-15),color)

func seat_label(text,at,color):
	var width = 42 if text.length()>2 else 22
	var x = clampf(at.x,width/2+2,638-width/2)
	box(x-width/2,at.y-8,width,14,INK)
	label(text,x,at.y+3,11,color,true)
