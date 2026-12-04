extends Area2D
class_name IdiotFinish

signal level_finished
var triggered := false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not triggered and body is IdiotPlayer:
		triggered = true
		set_deferred("monitoring", false)
		level_finished.emit()
