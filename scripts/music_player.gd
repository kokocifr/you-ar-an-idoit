extends AudioStreamPlayer
class_name IdiotMusicPlayer

@export var loop_enabled := true

func _ready() -> void:
	if stream is AudioStreamMP3:
		var mp3 := stream as AudioStreamMP3
		mp3.loop = loop_enabled
		mp3.loop_offset = 0.0
	finished.connect(_restart_if_needed)
	play()

func _restart_if_needed() -> void:
	if loop_enabled and not playing:
		play()
