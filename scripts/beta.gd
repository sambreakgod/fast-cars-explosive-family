extends RefCounted

const ISSUES = "https://github.com/sambreakgod/fast-cars-explosive-family/issues/new"
var version = ProjectSettings.get_setting("application/config/version")
var origin = "settings"
var overlay = false
var note = ""
var context = ""
var timing = ""
var fps = 0
var worst_ms = 0.0
var elapsed = 0.0
var frames = 0
var peak = 0.0
var last_frame = 0

# Measure wall time before the simulation clamps its delta. Exclude menu time.
func reset_sample():
	last_frame = 0
	elapsed = 0
	frames = 0
	peak = 0
	timing = ""

func sample(active, now):
	if not active:
		last_frame = 0
		return
	if last_frame:
		var ms = (now-last_frame)*.001
		elapsed+=ms
		peak = maxf(peak,ms)
		frames+=1
		if elapsed>=1000:
			fps = roundi(frames*1000/elapsed)
			worst_ms = peak
			timing = "%d FPS / %.1f ms max"%[fps,worst_ms]
			elapsed = 0
			frames = 0
			peak = 0
	last_frame = now

func begin(g):
	origin = g.screen
	note = ""
	context = "Settings"
	if origin=="pause":
		context = "%s / Wave %02d / %s"%[g.MODES[g.mode],g.wave,g.DIFFICULTIES[g.p.difficulty]]
	elif origin=="pit":
		context = "Derby" if g.race.derby else "Sprint / "+g.Circuit.TRACKS[g.race.track]
	g.change("feedback")

func details():
	return "v%s / %s / %s"%[version,OS.get_name(),context]

func draft(bug):
	var questions = "Device, browser and controls used?\n\n"
	if bug:
		questions+="Steps to reproduce?\n1. \n\nExpected result?\n\nWhat happened instead?\n\nHow often?"
	else:
		questions+="First confusing moment?\n\nWhich wave or race felt too easy or hard?\n\nHow did rewards and upgrade prices feel?\n\nAny irritating sounds or slowdowns?\n\nWhat would bring you back?"
	return details()+"\n"+(timing+"\n" if timing else "")+"\n"+questions+"\n\nPlease leave out personal information and backup codes."

func url(bug):
	var title = "[%s %s] "%["Bug" if bug else "Feedback",version]
	return ISSUES+"?title="+title.uri_encode()+"&body="+draft(bug).uri_encode()

func action(id):
	match id:
		"meter":
			overlay = not overlay
		"bug_draft","survey":
			note = "If blocked, save the form instead."
			if OS.shell_open(url(id=="bug_draft"))!=OK: note = "Could not open GitHub. Save the form instead."
		"local_form":
			var form = draft(true)+"\n\nPlaytest feedback\n"+draft(false)
			if OS.has_feature("web"):
				JavaScriptBridge.download_buffer(form.to_utf8_buffer(),"fast-cars-feedback.txt","text/plain")
				note = "Check downloads for fast-cars-feedback.txt"
			elif DisplayServer.has_feature(DisplayServer.FEATURE_CLIPBOARD):
				DisplayServer.clipboard_set(form)
				note = "Copied. Paste into a private note."
			else: note = "Clipboard unavailable. Take a screenshot."
