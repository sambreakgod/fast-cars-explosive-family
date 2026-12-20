extends "res://scripts/lab.gd"

const CABINET_IDS = ["endless","survival","street","arena","challenges","train","scores","credits","lab","theatre"]
const CABINET_NAMES = ["Endless","Survival","Street Wars  /  2P","Maximum Carnage","Challenges","Learn to play","High scores","Credits","Baby Lab","Story theatre"]
const TINTS = [Color("4afce1"),Color("ffcc54"),Color("ff5756")]

func arcade():
	heading("Arcade")
	for i in CABINET_IDS.size():
		var x = 32+(i%2)*294
		var y = 78+(i/2)*44
		button(CABINET_IDS[i],CABINET_NAMES[i],x,y,283,38)
		box(x+269,y+9,3,19,INK if cursor==i else ICE if i%2 else PINK)
	button("showroom","Showroom / Race",33,308,280,39)
	button("menu","Back",322,308,279,39)

func tour_menu():
	heading("World Tour")
	label("Protect both vans in each city for the secret ending",320,84,11,ICE,true)
	for i in 3:
		var x = 17+i*204
		var unlocked = p.route>10*i
		draw_texture_rect_region(PANORAMA,Rect2(x,99,194,119),Rect2(i*680+[20,380,36][i]+round(10*sin(clock+i)),31,194,119))
		box(x,99,194,3,TINTS[i])
		box(x,187,194,31,Color("0b0626de"))
		label(DESTINATIONS[i],x+97,208,14,WHITE,true)
		if p.rescues & (1<<i):
			sprite(BADGES,0,24,24,Vector2(x+170,121))
		var first = i*10+1
		var n = p.tour if (p.tour-1)/10==i else first
		button("leg"+str(i),"Wave %02d"%n if unlocked else "Beat %02d"%(first-1),x,222,194,38)
		label(FORECAST[i],x+97,280,11,TINTS[i],true)
	label("Best %08d"%p.tour_score,112,328,11,YELLOW,true)
	button("menu","Back",222,303,196,39)
	button("theatre","Theatre",428,303,193,39)

func tour_play(n):
	start(TOUR,n)
	if n%10==1: comic(6+tour_city())

func scene_open(n):
	if n<=5: return p.best>n*10
	if n<=8: return p.route>(n-6)*10
	return p.endings & (1 if n==9 else 2)

func theatre():
	heading("Story theatre")
	label("Original cut" if cinema_page==0 else "World Tour",320,87,14,ICE,true)
	for i in 6:
		var n = cinema_page*6+i
		var x = 29+i%2*298
		var y = 109+i/2*55
		var caption = ISSUES[n] if scene_open(n) else "Locked"
		button("reel"+str(n),"%02d   %s"%[n+1,caption],x,y,284,44)
	label("Scenes unlock as you play. Replays leave your saves alone.",320,289,10,WHITE,true)
	button("flip","World Tour" if cinema_page==0 else "Original cut",91,306,222,38)
	button("menu","Back",320,306,222,38)

func tour_weather():
	var place = tour_city()
	var heavy = storm()
	var count = 12 if p.lite else 88 if heavy else 27
	if place==0 and heavy and not p.lite and fmod(age,3.5)<.12:
		box(0,38,640,246,Color(WHITE,.13))
	if place==1 and heavy: box(0,38,640,246,Color(YELLOW,.09))
	for n in count:
		var at = Vector2(fposmod(97*n+age*[-53,209,22][place],640),fposmod(n*31+age*[204,14,-63][place],245)+39)
		match place:
			0: draw_line(at,at+Vector2(-3,9),Color(ICE,.42))
			1: box(at.x,at.y,9+n%15,1,Color(YELLOW,.48))
			2: box(at.x+sin(age*4+n)*7,at.y,2,2+n%3,YELLOW if n%4==0 else PINK)
