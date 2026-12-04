extends Node2D
class_name IdiotVisualEffects

@export_range(0.0, 1.0, 0.05) var random_glitch_chance := 0.16
@export_range(0.05, 0.5, 0.05) var toggle_effect_duration := 0.16
@export_range(0.05, 0.5, 0.05) var death_effect_duration := 0.26
var rng := RandomNumberGenerator.new()
var active_time := 0.0
var effect_kind := ""
var next_random_event := 3.0
var fragments: Array[Rect2] = []
var offsets: Array[float] = []

func _ready() -> void:
	rng.randomize()
	set_process(true)

func trigger_jump() -> void:
	_trigger("jump", 0.10, 2)

func trigger_toggle() -> void:
	_trigger("toggle", toggle_effect_duration, 5)

func trigger_death() -> void:
	_trigger("death", death_effect_duration, 10)

func trigger_respawn() -> void:
	_trigger("respawn", 0.20, 5)

func _trigger(kind: String, duration: float, count: int) -> void:
	effect_kind = kind
	active_time = duration
	fragments.clear()
	offsets.clear()
	var viewport := get_viewport_rect().size
	for index in range(count):
		var y := rng.randf_range(40.0, viewport.y - 40.0)
		fragments.append(Rect2(rng.randf_range(0.0, viewport.x - 40.0), y, rng.randf_range(10.0, 70.0), rng.randf_range(2.0, 9.0)))
		offsets.append(rng.randf_range(-18.0, 18.0))
	queue_redraw()

func _process(delta: float) -> void:
	var manager := get_tree().get_first_node_in_group("visual_effects_manager") as IdiotEffectsManager
	if manager != null and manager.get_intensity() <= 0.0:
		active_time = 0.0
		return
	if active_time > 0.0:
		active_time -= delta
		queue_redraw()
	else:
		next_random_event -= delta
		if next_random_event <= 0.0:
			var frequency := manager.global_glitch_frequency if manager != null else 1.0
			next_random_event = rng.randf_range(2.5, 6.0) / maxf(frequency, 0.05)
			if rng.randf() < random_glitch_chance:
				_trigger("ambient", rng.randf_range(0.08, 0.18), rng.randi_range(3, 8))

func _draw() -> void:
	# Global screen-space corruption was intentionally removed. Object-level
	# block and decoration effects remain independent and active.
	return
