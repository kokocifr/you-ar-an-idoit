@tool
extends Node2D
class_name IdiotDecorativeBeam

@export var beam_size := Vector2(220, 12)
@export_range(1, 12, 1) var connector_count := 6
@export_range(0.0, 1.0, 0.05) var opacity := 0.52
var phase := 0.0

func _process(delta: float) -> void:
	phase += delta
	queue_redraw()

func _draw() -> void:
	var rect := Rect2(-beam_size * 0.5, beam_size)
	draw_rect(rect, Color(0.10, 0.10, 0.10, 0.85), true)
	for index in range(connector_count):
		var x := rect.position.x + (index + 0.5) * beam_size.x / float(maxi(connector_count, 1))
		draw_line(Vector2(x, rect.position.y - 4), Vector2(x, rect.end.y + 4), Color(0.42, 0.42, 0.42, opacity), 1.0)
