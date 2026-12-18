extends AudioStreamPlayer

var silent_driver = DisplayServer.get_name()=="headless"
var current = -1
var effects = []
var pool = []
var cursor = 0
var enabled = true

func _ready():
	volume_db = -12
	for i in 16:
		effects.append(load("res://audio/fx%d.ogg" % i))
		var voice = AudioStreamPlayer.new()
		add_child(voice)
		pool.append(voice)
	finished.connect(play)

func music(index):
	if silent_driver: return
	if current != index:
		current = index
		stream = load("res://audio/track%d.ogg" % index)
		play()
	stream_paused = not enabled

func fx(index, pitch = 1.0):
	if enabled and not silent_driver:
		var voice = pool[cursor]
		cursor = (cursor + 1) % pool.size()
		voice.stream = effects[index]
		voice.pitch_scale = pitch
		voice.volume_db = -12 if index < 10 else -18
		voice.play()

func _exit_tree():
	stop()
	for voice in pool:
		if is_instance_valid(voice):
			voice.stop()
