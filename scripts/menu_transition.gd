extends Control
class_name IdiotMenuTransition

signal finished
signal gameplay_revealed

var target := Vector2.ZERO
var elapsed := 0.0
var duration := 1.35
var rng := RandomNumberGenerator.new()
var fragments: Array[Dictionary] = []
var active := false
var gameplay_reveal_sent := false

func begin(spawn_position: Vector2) -> void:
	target = spawn_position
	elapsed = 0.0
	active = true
	gameplay_reveal_sent = false
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	rng.seed = 92041
	fragments.clear()
	for i in range(170):
		var origin := Vector2(rng.randf_range(0.0, size.x), rng.randf_range(0.0, size.y))
		var size_hint := Vector2(rng.randf_range(2.0, 18.0), rng.randf_range(1.0, 7.0))
		fragments.append({"origin": origin, "size": size_hint, "phase": rng.randf_range(0.0, 1.0), "rot": rng.randf_range(-1.5, 1.5)})
	queue_redraw()

func _process(delta: float) -> void:
	if not active:
		return
	elapsed += delta
	if not gameplay_reveal_sent and elapsed >= duration * 0.46:
		gameplay_reveal_sent = true
		gameplay_revealed.emit()
	queue_redraw()
	if elapsed >= duration:
		active = false
		visible = false
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		finished.emit()

func _draw() -> void:
	if not active:
		return
	var progress := clampf(elapsed / duration, 0.0, 1.0)
	# This is only a restrained transmission disturbance. Gameplay stays visible
	# underneath; the transition is carried by the fragments, not a fade.
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.01, 0.01, 0.01, 0.04 + (1.0 - progress) * 0.08), true)
	for fragment in fragments:
		var origin: Vector2 = fragment["origin"]
		var phase: float = fragment["phase"]
		var gather := clampf((progress - phase * 0.34) / 0.66, 0.0, 1.0)
		var jitter := Vector2(sin(elapsed * 31.0 + phase * 20.0), cos(elapsed * 27.0 + phase * 13.0)) * (1.0 - gather) * 34.0
		var position := origin.lerp(target, gather) + jitter
		var alpha := (0.18 + 0.82 * gather) * (1.0 - maxf(progress - 0.84, 0.0) * 5.0)
		var fragment_size: Vector2 = fragment["size"] * (1.0 - gather * 0.42)
		draw_set_transform(position, float(fragment["rot"]) * (1.0 - gather), Vector2.ONE)
		draw_rect(Rect2(-fragment_size * 0.5, fragment_size), Color(0.88, 0.88, 0.88, alpha), true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

