extends Node2D
class_name IdiotDeathEffect

@export var duration := 0.72
var elapsed := 0.0

func _ready() -> void:
	add_to_group("death_effects")
	queue_redraw()

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()
	if elapsed >= duration:
		queue_free()

func _draw() -> void:
	var progress := clampf(elapsed / duration, 0.0, 1.0)
	var fade := 1.0 - progress
	var radius := lerpf(7.0, 48.0, progress)
	draw_circle(Vector2.ZERO, radius * 0.35, Color(1, 1, 1, 0.18 * fade))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 24, Color.WHITE, maxf(1.0, 4.0 * fade))
	for index in range(10):
		var angle := TAU * float(index) / 10.0 + progress * 1.7
		var inner := Vector2.from_angle(angle) * radius * 0.28
		var outer := Vector2.from_angle(angle) * (radius + 18.0 * progress)
		draw_line(inner, outer, Color(1, 1, 1, fade), maxf(1.0, 3.0 * fade))
