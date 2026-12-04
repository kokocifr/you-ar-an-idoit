@tool
extends Node2D
class_name IdiotIndustrialPanel

@export var panel_size := Vector2(96, 44)
@export_range(1, 8, 1) var segment_count := 4
@export_range(0.0, 1.0, 0.05) var flicker_amount := 0.16
var phase := 0.0

func _process(delta: float) -> void:
	phase += delta
	queue_redraw()

func _draw() -> void:
	var rect := Rect2(-panel_size * 0.5, panel_size)
	var flicker := 1.0 - flicker_amount * maxf(0.0, sin(phase * 5.3))
	draw_rect(rect, Color(0.09, 0.09, 0.09, 0.84), true)
	for index in range(segment_count):
		var x := rect.position.x + 8.0 + index * (panel_size.x - 16.0) / float(maxi(segment_count, 1))
		draw_rect(Rect2(x, rect.position.y + 8, 8, panel_size.y - 16), Color(0.34, 0.34, 0.34, 0.7 * flicker), true)
	draw_line(rect.position + Vector2(6, 6), rect.position + Vector2(panel_size.x - 6, 6), Color(0.68, 0.68, 0.68, 0.55 * flicker), 1.0)
