extends Node
var music: AudioStreamPlayer
var voices: Array[AudioStreamPlayer] = []
var cursor := 0
var ad_active := false
var app_suspended := false

func _ready() -> void:
	music = AudioStreamPlayer.new()
	var track: AudioStreamWAV = load("res://assets/audio/pulse.wav")
	track.loop_mode = AudioStreamWAV.LOOP_FORWARD
	track.loop_begin = 0
	track.loop_end = roundi(track.get_length()*track.mix_rate)
	music.stream = track
	music.volume_db = -15
	add_child(music)
	for i in 6:
		var voice := AudioStreamPlayer.new()
		voice.volume_db = -9
		add_child(voice)
		voices.append(voice)
	apply()

func apply() -> void:
	if Store.data.settings.music:
		if not music.playing: music.play()
	else: music.stop()
	music.stream_paused=ad_active or app_suspended

func play(kind: String) -> void:
	if ad_active or app_suspended or not Store.data.settings.sound: return
	var player: AudioStreamPlayer = voices[cursor % voices.size()]
	cursor += 1
	player.stream = load("res://assets/audio/"+kind+".wav")
	player.play()

func haptic() -> void:
	if Store.data.settings.vibration and OS.get_name() == "Android": Input.vibrate_handheld(18)

func _notification(what: int) -> void:
	if music == null: return
	if what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]: app_suspended=true
	elif what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN]: app_suspended=false
	music.stream_paused=ad_active or app_suspended

func shutdown() -> void:
	music.stop()
	music.stream = null
	for voice in voices:
		voice.stop()
		voice.stream = null

func _exit_tree() -> void:
	shutdown()

func set_ad_active(active: bool) -> void:
	ad_active=active
	if music!=null: music.stream_paused=ad_active or app_suspended
	if active:
		for voice in voices: voice.stop()
