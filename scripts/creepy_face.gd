@tool
extends Node2D

@export_range(0.5, 2.0, 0.05) var face_scale := 1.0
@export var face_color := Color(0.02, 0.02, 0.02, 1.0)
@export var eye_color := Color(0.92, 0.92, 0.92, 1.0)

var animation_time := 0.0

func _ready() -> void:
	_keep_face_upright()

func _process(delta: float) -> void:
	animation_time += delta
	_keep_face_upright()
	queue_redraw()

func _keep_face_upright() -> void:
	var visual := get_parent() as Node2D
	if visual != null:
		# The cube's artwork has its own rotation; cancel it for the face so
		# the expression always reads upright to the player.
		rotation = -visual.rotation

func _draw() -> void:
	var s := face_scale
	var twitch := sin(animation_time * 2.7) * 0.25
	var left_eye := Vector2(-4.0, -2.0 + twitch) * s
	var right_eye := Vector2(4.0, -2.4 - twitch * 0.5) * s

	# Uneven, high-contrast eyes make the smile feel wrong without adding color.
	draw_circle(left_eye, 2.0 * s, face_color)
	draw_circle(right_eye, 1.55 * s, face_color)
	draw_circle(left_eye + Vector2(0.45, -0.35) * s, 0.55 * s, eye_color)
	draw_circle(right_eye + Vector2(0.25, -0.2) * s, 0.35 * s, eye_color)

	# Crooked brows.
	draw_line(Vector2(-7.0, -6.0) * s, Vector2(-1.5, -5.0) * s, face_color, 1.2 * s)
	draw_line(Vector2(1.5, -5.2) * s, Vector2(7.0, -6.5) * s, face_color, 1.2 * s)

	# A stretched, uneven grin with a small split at the center.
	var smile := PackedVector2Array([
		Vector2(-8.0, 3.0), Vector2(-5.0, 6.2), Vector2(-1.8, 4.7),
		Vector2(1.0, 7.0), Vector2(4.5, 4.8), Vector2(8.0, 2.5)
	])
	var scaled_smile := PackedVector2Array()
	for point in smile:
		scaled_smile.append(point * s)
	draw_polyline(scaled_smile, face_color, 1.8 * s, true)
	draw_line(Vector2(-5.8, 5.9) * s, Vector2(5.2, 5.5) * s, face_color, 1.0 * s)

	# Irregular teeth marks keep the smile readable at the player's small size.
	for tooth in [Vector2(-4.5, 5.2), Vector2(-1.4, 5.7), Vector2(2.0, 5.8), Vector2(4.8, 4.9)]:
		draw_line(tooth * s, (tooth + Vector2(0.0, 2.2)) * s, face_color, 0.8 * s)
