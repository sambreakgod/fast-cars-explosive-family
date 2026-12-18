extends AudioStreamPlayer

var silent_driver = DisplayServer.get_name()=="headless"
var current = -1
var effects = []
var pool = []
var cursor = 0
var enabled = true
var radio = AudioStreamPlayer.new()

func _ready():
	volume_db = -12
	add_child(radio)
	radio.volume_db = -6
	for i in 16:
		effects.append(load("res://audio/fx%d.ogg" % i))
		var voice = AudioStreamPlayer.new()
		add_child(voice)
		pool.append(voice)
	finished.connect(play)

func speak(speaker,index):
	var clip = load("res://audio/voice%d_%d.ogg"%[speaker,index])
	if enabled and not silent_driver:
		radio.stream = clip
		radio.play()
	return maxf(2.3,clip.get_length())

func music(index):
	if silent_driver: return
	if current != index:
		current = index
		stream = load("res://audio/track%d.ogg" % index)
		play()
	stream_paused = not enabled
	volume_db = move_toward(volume_db,-19 if radio.playing else -12,0.5)

func fx(index, pitch = 1.0):
	if enabled and not silent_driver:
		var voice = pool[cursor]
		cursor = (cursor + 1) % pool.size()
		voice.stream = effects[index]
		voice.pitch_scale = pitch
		voice.volume_db = -12 if index < 10 else -15
		voice.play()

func _exit_tree():
	stop()
	for voice in pool:
		if is_instance_valid(voice):
			voice.stop()
