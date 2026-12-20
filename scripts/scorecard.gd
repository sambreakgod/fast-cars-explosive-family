extends RefCounted

# Counts trigger pulls, not individual twins, ricochets or secondary blasts.
var shots := 0
var assists := 0
var kills := 0
var misses := 0
var civilians := 0
var bosses := 0
var peak := 0
var precision := 0
var seconds := 0.0
var clears := 0
var previous := {}
var origin := ""

func snapshot():
	return {"shots":shots,"assists":assists,"kills":kills,"misses":misses,"civilians":civilians,
		"bosses":bosses,"peak":peak,"precision":precision,"seconds":seconds,"clears":clears}

func begin():
	previous = snapshot()

func current():
	var delta = snapshot()
	for key in delta: delta[key]-=previous[key]
	# Combo carries across successful waves, so the run peak has no wave delta.
	delta.erase("peak")
	return delta

func grade(cleared):
	if not cleared: return "D"
	var wave = current()
	var faults = wave.misses + wave.civilians*2
	if faults>=5: return "D"
	if faults>=3: return "C"
	if faults>=2: return "B"
	if faults: return "A"
	return "S+" if wave.precision>=3 else "S"
