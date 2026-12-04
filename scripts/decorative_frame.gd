@tool
extends Node2D
class_name IdiotDecorativeFrame

@export var frame_size := Vector2(180, 72)
@export_range(1, 6, 1) var inset_count := 3
@export_range(0.0, 1.0, 0.05) var opacity := 0.48
@export_range(0.0, 1.0, 0.05) var pulse := 0.12
@export var animate := true
var phase := 0.0

func _process(delta: float) -> void:
	if animate:
		phase += delta
		queue_redraw()

func _draw() -> void:
	var alpha := opacity * (1.0 + sin(phase * 0.7) * pulse if animate else 1.0)
	var line := Color(0.58, 0.58, 0.58, alpha)
	var bounds := Rect2(-frame_size * 0.5, frame_size)
	draw_line(bounds.position, bounds.position + Vector2(26, 0), line, 2.0)
	draw_line(bounds.end - Vector2(26, 0), bounds.end, line, 2.0)
