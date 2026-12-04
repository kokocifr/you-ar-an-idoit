extends Control
class_name IdiotMenuVideo

@export_range(0.0, 2.0, 0.05) var grain_intensity := 0.55
@export_range(0.0, 2.0, 0.05) var scanline_intensity := 0.45
@export_range(0.0, 2.0, 0.05) var corruption_intensity := 0.75

var elapsed := 0.0
var rng := RandomNumberGenerator.new()
var tear_seed := 0.0
var exposure := 1.0
var frozen := false
var freeze_timer := 0.0

func _ready() -> void:
	rng.seed = 44117
	queue_redraw()

func _process(delta: float) -> void:
	if frozen:
		freeze_timer -= delta
		if freeze_timer <= 0.0:
			frozen = false
	else:
		elapsed += delta
		if rng.randf() < delta * 0.12 * corruption_intensity:
			tear_seed = rng.randf_range(-16.0, 16.0)
		if rng.randf() < delta * 0.018 * corruption_intensity:
			frozen = true
			freeze_timer = rng.randf_range(0.08, 0.22)
		if rng.randf() < delta * 0.22 * corruption_intensity:
			exposure = rng.randf_range(0.78, 1.12)
		else:
			exposure = move_toward(exposure, 1.0, delta * 1.8)
	queue_redraw()

func _draw() -> void:
	var bounds := Rect2(Vector2.ZERO, size)
	draw_rect(bounds, Color(0.015, 0.015, 0.015, 1.0))
	if size.x <= 2.0 or size.y <= 2.0:
		return

	var frame_shift := sin(elapsed * 1.7) * 7.0 + tear_seed
	var fade_width := maxf(size.x * 0.24, 90.0)
	var frame_rect := Rect2(fade_width * 0.42, size.y * 0.13, size.x * 0.82, size.y * 0.68)
	# Four individual recovered frames with hard boundaries and independent drift.
	for frame in range(4):
		var frame_pos := frame_rect.position + Vector2(sin(elapsed * (0.65 + frame * 0.17) + frame) * 10.0 + frame_shift * 0.16, frame * 112.0 - 52.0)
		var frame_size := Vector2(frame_rect.size.x * (0.74 + frame * 0.06), 100.0 + (frame % 2) * 24.0)
		var frame_box := Rect2(frame_pos, frame_size)
		var alpha := (0.18 + frame * 0.035) * exposure
		draw_rect(frame_box, Color(0.24 + frame * 0.06, 0.24 + frame * 0.06, 0.24 + frame * 0.06, alpha), true)
		draw_rect(frame_box, Color(0.68, 0.68, 0.68, alpha * 1.7), false, 1.0)
		for bar in range(4 + frame):
			var y := frame_box.position.y + 14.0 + bar * 18.0 + sin(elapsed * 1.2 + bar + frame) * 3.0
			draw_rect(Rect2(frame_box.position.x + 10.0, y, frame_box.size.x - 20.0, 2.0), Color(0.84, 0.84, 0.84, alpha * 0.75), true)
		if frame == 1 or frame == 3:
			draw_line(frame_box.position + Vector2(18, frame_box.size.y - 24), frame_box.position + Vector2(frame_box.size.x - 18, frame_box.size.y - 24), Color(0.9, 0.9, 0.9, alpha), 1.0)
			draw_line(frame_box.position + Vector2(18, frame_box.size.y - 12), frame_box.position + Vector2(frame_box.size.x * 0.66, frame_box.size.y - 12), Color(0.9, 0.9, 0.9, alpha * 0.7), 1.0)

	# Faint subject-like archival shapes, not a static noise texture.
	var subject_center := Vector2(frame_rect.position.x + frame_rect.size.x * 0.55 + frame_shift, frame_rect.position.y + frame_rect.size.y * 0.48)
	draw_circle(subject_center, 64.0 + sin(elapsed) * 3.0, Color(0.68, 0.68, 0.68, 0.15 * exposure))
	draw_rect(Rect2(subject_center + Vector2(-88, 30), Vector2(176, 82)), Color(0.08, 0.08, 0.08, 0.6), true)
	draw_line(subject_center + Vector2(-75, 44), subject_center + Vector2(72, 35), Color(0.78, 0.78, 0.78, 0.38), 2.0)

	# Horizontal tearing bands.
	for tear in range(5):
		if sin(elapsed * 0.7 + tear * 2.1) > 0.72:
			var y := fposmod(tear * 93.0 + elapsed * (18.0 + tear * 4.0), size.y)
			var offset := sin(elapsed * 9.0 + tear) * 18.0 * corruption_intensity
			draw_rect(Rect2(fade_width * 0.55 + offset, y, size.x * 0.47, 3.0 + tear % 3), Color(0.8, 0.8, 0.8, 0.22), true)

	# Scanlines and restrained film grain.
	for y in range(0, int(size.y), 4):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.72, 0.72, 0.72, 0.06 * scanline_intensity), 1.0)
	for grain in range(90):
		var gx := fposmod(float(grain * 83) + elapsed * (22.0 + grain % 5), size.x)
		var gy := fposmod(float(grain * 47) + elapsed * (11.0 + grain % 7), size.y)
		var fade := clampf((gx - fade_width * 0.35) / fade_width, 0.0, 1.0)
		draw_rect(Rect2(gx, gy, 1.0 + grain % 3, 1.0), Color(0.85, 0.85, 0.85, grain_intensity * fade * 0.16), true)

	# Smooth black fade over the video feed's left edge.
	for step in range(24):
		var x := float(step) / 24.0 * fade_width
		var alpha := 1.0 - float(step) / 24.0
		draw_rect(Rect2(x, 0, fade_width / 24.0 + 1.0, size.y), Color(0.015, 0.015, 0.015, alpha), true)
