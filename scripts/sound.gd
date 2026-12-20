extends AudioStreamPlayer

# Levels are relative to the peak-normalized assets. Keep engines and UI in
# the background, even when the effects control is turned all the way up.
const TRIM = [-13,-13,-13,-13,-13,-14,-13,-13,-10,-15,-17,-17,-13,-16,-15,-16,-18,-14,-14,-15,-16,-15,-15,-15,-15,-15,-15,-17]
var silent_driver = DisplayServer.get_name()=="headless"
var current = -1
var effects = []
var pool = []
var last_played = {}
var enabled = true
var radio = AudioStreamPlayer.new()
var alternate = AudioStreamPlayer.new()
var deck = 0
var fade = 1.0
var gain = 0.0
var music_level = 0.0
var fx_level = 0.0
var voice_level = 0.0

func _ready():
	volume_db = -80
	add_child(alternate)
	add_child(radio)
	for i in TRIM.size():
		effects.append(load("res://audio/fx%d.ogg" % i))
	for i in 6:
		var player = AudioStreamPlayer.new()
		add_child(player)
		pool.append(player)

func configure(settings):
	enabled = settings.sound
	music_level = settings.music_level/10.0 if enabled else 0.0
	fx_level = settings.fx_level/10.0 if enabled else 0.0
	voice_level = settings.voice_level/10.0 if enabled else 0.0
	if voice_level==0: radio.stop()
	else: radio.volume_db = -10+linear_to_db(voice_level)
	for player in pool:
		if player.playing:
			if fx_level==0: player.stop()
			else: player.volume_db = player.get_meta("trim")+linear_to_db(fx_level)
	if music_level==0:
		stop()
		alternate.stop()
		current = -1
		gain = 0.0

func speak(speaker,index):
	if silent_driver or voice_level==0 or radio.playing: return 2.6
	radio.stream = load("res://audio/voice%d_%d.ogg"%[speaker,index])
	radio.play()
	return maxf(2.3,radio.stream.get_length())

func music(index,dt,quiet=false):
	if silent_driver or music_level==0: return
	if current!=index:
		current = index
		deck = 1-deck
		fade = 0.0
		var incoming = alternate if deck else self
		incoming.volume_db = -80
		incoming.stream = load("res://audio/track%d.ogg"%index)
		incoming.play()
	var target_gain = music_level*(.25 if quiet else .32 if radio.playing else .55)
	gain = move_toward(gain,target_gain,dt*1.5)
	fade = minf(1.0,fade+dt*2.0)
	var active = alternate if deck else self
	var previous = self if deck else alternate
	active.volume_db = linear_to_db(maxf(.0001,gain*fade))
	if previous.playing:
		if fade==1: previous.stop()
		else: previous.volume_db = linear_to_db(maxf(.0001,gain*(1-fade)))

func fx(index, pitch=1.0):
	if silent_driver or fx_level==0: return
	var now = Time.get_ticks_msec()
	var gap = 2300 if index in [10,27] else 320 if index in [11,12,14] else 115 if index==8 else 65
	var group = 10 if index==27 else index
	if now-last_played.get(group,-3000)<gap: return
	for player in pool:
		if player.playing: continue
		last_played[group] = now
		player.stream = effects[index]
		player.pitch_scale = pitch
		player.set_meta("trim",TRIM[index])
		player.volume_db = TRIM[index]+linear_to_db(fx_level)
		player.play()
		return
