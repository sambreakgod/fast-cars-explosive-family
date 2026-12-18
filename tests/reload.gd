extends SceneTree

func _initialize():
	if OS.get_environment("FAMILY_TEST")!="isolated" or not OS.get_user_data_dir().contains("family-test"):
		quit(2)
		return
	var profile = load("res://scripts/profile.gd").new()
	profile.load_save()
	if profile.data.up[1]!=1 or profile.data.best!=51 or profile.data.scores[1]<=0:
		printerr("FAIL saved progress across process restart")
		quit(1)
		return
	print("PASS saved progress across process restart")
	quit()
