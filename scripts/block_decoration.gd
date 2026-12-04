@tool
extends Node2D
class_name IdiotBlockDecoration

@export_enum("Industrial Frame", "Glitch Corridor", "Dense Mechanical", "Minimalist") var style := 0
@export var animate_detail := true
@export_range(0.0, 1.0, 0.05) var detail_opacity := 0.72
@export_range(0.0, 1.0, 0.05) var shiver_intensity := 0.22
@export_range(0.0, 1.0, 0.05) var flicker_amount := 0.18
@export_range(0.1, 4.0, 0.1) var animation_speed := 1.0
@export_range(0.0, 1.0, 0.05) var instability := 0.28
var phase := 0.0
var seed_value := 0.0
var shiver := Vector2.ZERO
var brightness := 1.0
var flicker := 1.0

func _ready() -> void:
	seed_value = float(abs(hash(get_path()))) * 0.000013

func _notification(what: int) -> void:
	if what == NOTIFICATION_EDITOR_PRE_SAVE:
		queue_redraw()

func _process(delta: float) -> void:
	if animate_detail:
		phase += delta * animation_speed
		var slow := sin(phase * (0.43 + fmod(seed_value, 0.17)))
		var jitter := sin(phase * (2.1 + fmod(seed_value, 1.3)) + seed_value)
		shiver = Vector2(jitter, sin(phase * 1.7 + seed_value)) * shiver_intensity * instability
		brightness = 0.92 + slow * 0.08
		flicker = 1.0
		if fmod(phase + seed_value, 3.8) > 3.63:
			flicker = 1.0 - flicker_amount * (0.5 + 0.5 * sin(phase * 17.0))
		queue_redraw()

func _draw() -> void:
	var dark := Color(0.08, 0.08, 0.08, 0.92)
	var mid := Color(0.42, 0.42, 0.42, detail_opacity * brightness * flicker)
	var light := Color(0.68, 0.68, 0.68, detail_opacity * brightness * flicker)
	var faint := Color(0.22, 0.22, 0.22, detail_opacity)
	var box := Rect2(-46 + shiver.x, -10 + shiver.y, 92, 20)
	draw_rect(box, Color(0.10, 0.10, 0.10, 0.78), true)
	draw_line(Vector2(-43, -7), Vector2(43, -7), light, 1.0)
	draw_line(Vector2(-43, 7), Vector2(43, 7), faint, 1.0)

	match style:
		0:
			draw_rect(Rect2(-34, -5, 68, 10), dark, true)
			draw_line(Vector2(-29, 4), Vector2(-16, 4), light, 1.0)
			draw_line(Vector2(16, 4), Vector2(29, 4), light, 1.0)
			draw_line(Vector2(-42, -9), Vector2(-34, -9), light, 1.0)
			draw_line(Vector2(34, 9), Vector2(42, 9), light, 1.0)
		1:
			for index in range(5):
				var x := -36.0 + index * 18.0
				draw_line(Vector2(x, -7), Vector2(x + 7, 7), mid, 1.0)
			draw_rect(Rect2(-42, -4, 10, 8), dark, true)
			draw_rect(Rect2(32, -4, 10, 8), dark, true)
			draw_line(Vector2(-42, -4), Vector2(-32, -4), light, 1.0)
			draw_line(Vector2(32, 4), Vector2(42, 4), light, 1.0)
		2:
			draw_rect(Rect2(-38, -6, 20, 12), dark, true)
			draw_rect(Rect2(18, -6, 20, 12), dark, true)
			for x in [-34.0, -28.0, 24.0, 30.0]:
				draw_rect(Rect2(x, -2, 3, 4), light, true)
			draw_line(Vector2(-13, -8), Vector2(-13, 8), light, 1.0)
			draw_line(Vector2(13, -8), Vector2(13, 8), light, 1.0)
		3:
			draw_line(Vector2(-30, 0), Vector2(30, 0), mid, 1.0)
			draw_rect(Rect2(-6, -4, 12, 8), dark, true)

	if animate_detail:
		var pulse := 0.45 + sin(phase * (1.7 + fmod(seed_value, 0.5))) * 0.18
		draw_rect(Rect2(-2 + shiver.x * 1.5, -8 + shiver.y, 4, 1), Color(0.7, 0.7, 0.7, pulse * flicker), true)
		if fmod(phase + seed_value, 5.4) > 5.12:
			draw_rect(Rect2(-40 + shiver.x, -1 + shiver.y, 12, 2), Color(0.75, 0.75, 0.75, 0.25 * flicker), true)
