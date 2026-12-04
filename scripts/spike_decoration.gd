@tool
extends Node2D

@export var pulse := true
var time := 0.0

func _process(delta: float) -> void:
	if pulse:
		time += delta
		queue_redraw()

func _draw() -> void:
	var pulse_alpha := 0.55 + sin(time * 2.0) * 0.12 if pulse else 0.55
	var outline := Color(0.72, 0.72, 0.72, pulse_alpha)
	var dark := Color(0.08, 0.08, 0.08, 0.95)
	draw_polygon(PackedVector2Array([Vector2(-18, 12), Vector2(0, -12), Vector2(18, 12)]), PackedColorArray([dark]))
	draw_line(Vector2(-8, 10), Vector2(0, -6), Color(0.48, 0.48, 0.48, pulse_alpha), 1.0)
	draw_line(Vector2(0, -6), Vector2(8, 10), Color(0.30, 0.30, 0.30, pulse_alpha), 1.0)
	draw_line(Vector2(-12, 12), Vector2(12, 12), Color(0.55, 0.55, 0.55, pulse_alpha), 1.0)
