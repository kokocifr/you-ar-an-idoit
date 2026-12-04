@tool
extends Node2D
class_name IdiotFragmentEffect

@export var area_size := Vector2(160, 80)
@export_range(4, 32, 1) var fragment_count := 12
@export_range(0.0, 1.0, 0.05) var intensity := 0.5
@export_range(0.1, 4.0, 0.1) var speed := 1.0
var phase := 0.0

func _process(delta: float) -> void:
	phase += delta * speed
	queue_redraw()

func _draw() -> void:
	for index in range(fragment_count):
		var t := float(index) * 1.618
		var x := fmod(t * 53.0, area_size.x) - area_size.x * 0.5
		var y := fmod(t * 29.0, area_size.y) - area_size.y * 0.5
		var drift := Vector2(sin(phase * 2.0 + t), cos(phase * 1.7 + t)) * 8.0 * intensity
		var alpha := 0.12 + 0.18 * (0.5 + 0.5 * sin(phase * 2.4 + t))
		draw_rect(Rect2(Vector2(x, y) + drift, Vector2(4 + index % 5, 2 + index % 3)), Color(0.62, 0.62, 0.62, alpha), true)
