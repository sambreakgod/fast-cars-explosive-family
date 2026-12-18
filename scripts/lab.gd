extends "res://scripts/street.gd"

const LAB_ART = preload("res://art/lab.png")
var lab_note = ""
var lab_until = 0.0

func portrait(id,frame,pos,zoom,tint=Color.WHITE):
	if id>=15:
		var suit = 4 if p.midnight & (1<<Powers.tier_index(id)) else 0
		sprite(preload("res://art/boost.png"),id-15+4*(frame+suit),16,16,pos,zoom,tint)
	elif id>=9:
		var suit = 4 if p.midnight & (1<<(id-9)) else 0
		sprite(LAB_ART,id-9+6*(frame+suit),16,16,pos,zoom,tint)
	else:
		sprite(ACTIONS,id+8*frame,16,16,pos,zoom,tint)

func outfit_gate():
	return 60 if specimen<3 else 180

func lab_action(id):
	var mask = 1<<specimen
	lab_note = ""
	if id=="bank":
		boost_page = not boost_page
		specimen = 2 if boost_page else 0
		cursor = 0
		return
	if id.begins_with("sample"):
		specimen = int(id.right(1))
		cursor = specimen-(2 if boost_page else 0)
		sound.fx(17+specimen+(4 if boost_page else 0))
		return
	match id:
		"equip":
			if boost_page:
				p.boost ^= mask
				p.gear &= ~mask
			else:
				p.gear ^= mask
				p.boost &= ~mask
			cursor = 4 if boost_page else 6
		"research":
			var price_tag = 75*(1+p.lab_up[specimen])
			cursor = 5 if boost_page else 7
			if p.lab_up[specimen]>=3: lab_note = "Fully upgraded"
			elif p.coins<price_tag: lab_note = "Need %d more coins"%(price_tag-p.coins)
			else:
				p.coins-=price_tag
				p.lab_up[specimen]+=1
				lab_note = "Upgrade installed"
				sound.fx(9)
		"costume":
			cursor = 6 if boost_page else 8
			if p.survival_time>=outfit_gate(): p.midnight ^= mask
			else: lab_note = "Survive "+stopwatch(outfit_gate())+" to unlock Midnight"
	lab_until = clock+2
	profile.save()

func lab_menu():
	heading("Baby Lab")
	label("%d COINS"%p.coins,564,47,12,YELLOW,true)
	var frame = int(clock*6)%4
	var bank = p.boost if boost_page else p.gear
	var offset = 4 if boost_page else 0
	var index = specimen+offset
	for i in range(2 if boost_page else 0,6):
		var x = 17+(i-2)*154 if boost_page else 17+i*102
		var width = 145 if boost_page else 95
		button("sample"+str(i),"",x,68,width,60)
		portrait(9+i+offset,frame if i==specimen else 0,Vector2(x+width/2,97),2.6)
		label(str(i+2),x+17,123,10,INK if buttons.size()-1==cursor else WHITE)
		if bank & (1<<i): box(x+width-17,75,9,9,ICE)
	var accent = Powers.COLORS[index]
	box(19,143,145,139,Color("221846"))
	for j in 6: box(23,146+j*25,137,1,Color(accent,.16))
	draw_arc(Vector2(91,212),59,clock,clock+4.7,32,accent,2)
	portrait(9+index,frame,Vector2(91,212+3*sin(clock*5)),6.4)
	label(Powers.NAMES[index],183,161,18,accent)
	label(Powers.HELP[index],183,182,12,WHITE)
	var equipped = loadout(specimen+1)
	var enabled = bank & (1<<specimen)
	var tier = p.lab_up[specimen]
	label("Slot %d  /  %s   /   Tier %d/3"%[specimen+2, Powers.NAMES[equipped-9] if equipped>=9 else AMMO[specimen+1],tier],183,201,11,ICE)
	button("equip","Restore" if enabled else "Equip",179,212,125,37)
	button("research","Max tier" if tier==3 else "+%d px  $%d"%[8,75*(tier+1)],309,212,158,37)
	var suit = "Midnight" if p.midnight & (1<<specimen) else "Classic"
	button("costume",suit if p.survival_time>=outfit_gate() else "Suit "+stopwatch(outfit_gate()),472,212,152,37)
	var tip = ["Blast range","Vortex range","Range and dance duration","Range and one extra arc","Range and freeze duration","Range and one more rocket","Turret range","Steal range","Reverse range","Rebate blast range"][index]
	label(lab_note if clock<lab_until and lab_note!="" else "Upgrade / "+tip,183,272,11,YELLOW)
	button("range","Firing range",18,302,203,40)
	button("survival","Survival",226,302,190,40)
	button("menu","Back",421,302,202,40)
	button("bank","< Classic" if boost_page else "Boost >",12,23,151,38)

func survival_menu():
	heading("Survival")
	label("One city   /   No repairs   /   No breaks",320,88,14,YELLOW,true)
	for i in 6:
		portrait(9+i,int(clock*5+i)%4,Vector2(122+i*79,131+sin(clock*4+i)*4),3.1)
	label("Random perk + ammo every minute. Boss every 3 minutes.",320,189,12,WHITE,true)
	label("Midnight suits unlock at 01:00 and 03:00",320,213,12,ICE,true)
	label("Best   %s      Score   %08d"%[stopwatch(p.survival_time),p.survival_best],320,262,16,YELLOW,true)
	button("survive","Start run",23,301,195,40)
	button("lab","Baby Lab",223,301,194,40)
	button("menu","Back",422,301,195,40)

func field_art():
	for field in fields:
		var color = Powers.COLORS[field.id-9]
		var at = field.pos
		var t = field.life/field.duration
		var r = field.reach
		match field.id:
			15:
				draw_arc(at,r,0,TAU,42,Color(color,.34),1)
				portrait(15,int(age*8)%4,at,1.75)
				label(str(4-field.fired),at.x,at.y-16,10,ICE,true)
			16:
				portrait(16,int(age*8)%4,field.car.pos-Vector2(0,21),1.4)
			17:
				for i in 3:
					draw_arc(at,r*fmod(t*2+i*.33,1),0,TAU,36,Color(color,1-t),2)
			9,10:
				for i in (1 if p.lite else 3):
					var distance = r*(1-fmod(t+i*.33,1))
					draw_arc(at,distance,age*5+i,age*5+i+5.3,28,Color(color,.7),2)
				if field.id==10:
					draw_circle(at,13,INK)
					draw_arc(at,14,age*8,age*8+5,18,WHITE,2)
			11,13:
				draw_arc(at,r,0,TAU,40,Color(color,.65),2)
				for i in (6 if p.lite else 21):
					var pt = at+Vector2.from_angle(i*2.4+field.life*.4)*r*sqrt((i+1)/22.0)
					if field.id==11: box(pt.x,pt.y,6,4,Powers.COLORS[(i+int(age*5))%6])
					else: draw_line(pt-Vector2(4,-2),pt+Vector2(4,-2),Color(ICE,.6),2)
			12:
				for link in field.links:
					var prev = link[0]
					for j in range(1,9):
						var point = link[0].lerp(link[1],j/8.0)
						if j<8: point.y+=sin(j*5+age*35)*7
						draw_line(prev,point,color,4)
						draw_line(prev,point,WHITE,1)
						prev = point

func career():
	heading("Career")
	var rows = [["Wrecks",p.kills],["Boss wins",p.boss_wins],["Largest pileup",p.best_chain],
		["Bullseyes",p.perfect],["Coins earned",p.earned],["Survival",stopwatch(p.survival_time)]]
	for i in rows.size():
		label(rows[i][0],40,90+22*i,12,WHITE)
		label(str(rows[i][1]),220,90+22*i,12,YELLOW)
	sprite(hero_sheet(),hero_index()+int(clock*3)%2,80,86,Vector2(480,134),1.55)
	label("Prestige %d    /    Rival wins %d   Lost %d"%[p.prestige,p.duels,p.losses],320,225,12,ICE,true)
	for i in 3:
		var title = profile.TITLES[i+8]
		var x = 110+210*i
		label(title,x,250,13,YELLOW if title in p.awards else GREY,true)
		label(["Wreck 5 in one blast","Fire all 6 / Mint","Beat 10 bosses / Ember"][i],x,272,10,WHITE,true)
	button("paint","Suit / "+PAINT_NAMES[p.paint],79,302,239,41)
	button("scores","Back",326,302,235,41)
