@tool
extends Node2D
class_name IdiotGlitchLayout

enum LayoutStyle { INDUSTRIAL_FRAME, CORRIDOR, DENSE_STRUCTURE, MINIMAL }
@export var layout_style: LayoutStyle = LayoutStyle.INDUSTRIAL_FRAME
@export_range(0.0, 1.0, 0.05) var glitch_intensity := 0.3
@export_range(0.1, 8.0, 0.1) var glitch_interval := 4.5
@export_range(0.05, 1.0, 0.05) var glitch_duration := 0.22
@export_range(0.0, 1.0, 0.05) var pulse_intensity := 0.12
@export_range(0.0, 1.0, 0.05) var distortion_probability := 0.35
@export_range(1, 8, 1) var tear_sections := 5
@export_range(0, 4, 1) var ghost_copies := 2
@export var animate := true
var phase := 0.0
var glitch_time := 0.0
var next_glitch := 2.0
var seed_value := 0.0

func _ready() -> void:
	seed_value = float(abs(hash(get_path()))) * 0.000011
	queue_redraw()

func _process(delta: float) -> void:
	if not animate:
		return
	phase += delta
	if glitch_time > 0.0:
		glitch_time -= delta
	else:
		next_glitch -= delta
		if next_glitch <= 0.0:
			next_glitch = glitch_interval * (0.72 + fmod(seed_value, 0.46))
			if fmod(phase + seed_value, 1.0) < distortion_probability:
				glitch_time = glitch_duration
	queue_redraw()

func _draw() -> void:
	var pulse := 1.0 + sin(phase * 0.7 + seed_value) * pulse_intensity
	var line := Color(0.55, 0.55, 0.55, 0.28 * pulse)
	var faint := Color(0.28, 0.28, 0.28, 0.34)
	var bounds := Rect2(-90, -34, 180, 68)
	_draw_structure(bounds, line, faint)
	if glitch_time > 0.0:
		_draw_tear_bands(bounds, line)
		_draw_ghost_layout(bounds, line)

func _draw_structure(bounds: Rect2, line: Color, faint: Color) -> void:
	draw_line(Vector2(-78, -22), Vector2(78, -22), faint, 1.0)
	draw_line(Vector2(-78, 22), Vector2(42, 22), line, 1.0)
	match layout_style:
		LayoutStyle.INDUSTRIAL_FRAME:
			draw_line(Vector2(-90, -34), Vector2(-62, -34), line, 2.0)
			draw_line(Vector2(62, 34), Vector2(90, 34), line, 2.0)
		LayoutStyle.CORRIDOR:
			for index in range(4):
				var x := -64.0 + index * 42.0
				draw_line(Vector2(x, -26), Vector2(x + 12, 26), faint, 1.0)
		LayoutStyle.DENSE_STRUCTURE:
			for index in range(5):
				draw_rect(Rect2(-66 + index * 30, -14, 18, 28), Color(0.18, 0.18, 0.18, 0.46), false, 1.0)
		LayoutStyle.MINIMAL:
			draw_line(Vector2(-35, 0), Vector2(35, 0), line, 1.0)

func _draw_tear_bands(bounds: Rect2, line: Color) -> void:
	var section_height := bounds.size.y / float(maxi(tear_sections, 1))
	for index in range(tear_sections):
		var band := Rect2(bounds.position + Vector2(0, index * section_height), Vector2(bounds.size.x, section_height - 1.0))
		var direction := -1.0 if index % 2 == 0 else 1.0
		var offset := direction * (4.0 + 10.0 * glitch_intensity) * sin(phase * 31.0 + index)
		draw_rect(Rect2(band.position + Vector2(offset, 0), band.size), Color(0.12, 0.12, 0.12, 0.42), true)
		draw_line(band.position + Vector2(offset, 1), band.position + Vector2(band.size.x * 0.82 + offset, 1), line, 1.0)
		if index % 2 == 0:
			draw_rect(Rect2(band.position + Vector2(offset * 1.5, band.size.y * 0.48), Vector2(34, 2)), line, true)

func _draw_ghost_layout(bounds: Rect2, line: Color) -> void:
	for index in range(ghost_copies):
		var ghost_offset := Vector2((index + 1) * 5.0 * glitch_intensity, -index * 2.0)
		draw_line(bounds.position + ghost_offset, bounds.position + ghost_offset + Vector2(bounds.size.x * 0.5, 0), Color(0.72, 0.72, 0.72, 0.16 / float(index + 1)), 1.0)
