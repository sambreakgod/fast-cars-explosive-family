extends RefCounted

# Hold only the last second and the best moment of this wave. No GPU readback.
const RATE = 20.0
const FIELDS = ["age","clock","cars","shots","fields","effects","wrecks","signs","spans","drops",
	"tin","ammo","walk_time","throw_time","flash","hit_timer","impact_at","frenzy","knockout","fallen","rush_break"]
var history = []
var clip = []
var weight = 0
var tail = 0
var elapsed = 0.0
var origin = ""
var caption = ""

func snapshot(g,copy):
	var frame = {}
	for key in FIELDS:
		var item = g.get(key)
		frame[key] = item.duplicate(true) if copy and item is Array else item
	frame["helicopter"] = g.patrol.helicopter
	frame["mark"] = g.patrol.mark
	frame["blocks"] = g.patrol.blocks.duplicate(true) if copy else g.patrol.blocks
	return frame

func display(g,frame):
	for key in FIELDS: g.set(key,frame[key])
	g.patrol.helicopter = frame.helicopter
	g.patrol.mark = frame.mark
	g.patrol.blocks = frame.blocks

func tick(g,dt):
	elapsed+=dt
	if elapsed<1.0/RATE: return
	elapsed = fmod(elapsed,1.0/RATE)
	var frame = snapshot(g,true)
	history.append(frame)
	if history.size()>22: history.pop_front()
	if tail>0:
		clip.append(frame)
		tail-=1

func mark(g,rank,title):
	if rank<weight: return
	weight = rank
	caption = title
	clip = history.duplicate()
	clip.append(snapshot(g,true))
	tail = 17
