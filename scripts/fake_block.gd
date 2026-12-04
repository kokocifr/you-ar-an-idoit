@tool
extends Node2D
class_name IdiotFakeBlock

enum FakeStyle { FLICKERING, DISPLACED, FRAGMENTED, DUPLICATE, UNSTABLE, CORRUPTED }
enum Direction { BOTH, LEFT, RIGHT, RANDOM }
@export_category("General")
@export var effects_enabled := true
@export var effect_profile: IdiotVisualEffectProfile
@export var random_seed := 1
@export var use_deterministic_randomization := true
@export var randomize_on_scene_start := true
@export var preview_paused := false
@export var preview_glitch := false
@export var preview_fragmentation := false
@export var preview_ghosting := false
@export var preview_tearing := false
@export_category("Horizontal Tearing")
@export var tearing_enabled := true
@export_range(0.1, 30.0, 0.1) var tearing_min_interval := 3.0
@export_range(0.1, 30.0, 0.1) var tearing_max_interval := 8.0
@export_range(0.0, 1.0, 0.05) var tearing_trigger_probability := 0.35
@export_range(1, 16, 1) var tearing_section_count := 4
@export_range(2.0, 100.0, 1.0) var tearing_min_section_height := 5.0
@export_range(2.0, 100.0, 1.0) var tearing_max_section_height := 24.0
@export_range(0.0, 40.0, 1.0) var tearing_min_displacement := 2.0
@export_range(0.0, 80.0, 1.0) var tearing_max_displacement := 12.0
@export var tearing_direction: Direction = Direction.BOTH
@export_range(0.02, 2.0, 0.01) var tearing_duration := 0.22
@export_range(0.1, 12.0, 0.1) var tearing_recovery_speed := 4.0
@export_range(0.0, 1.0, 0.05) var tearing_opacity := 0.55
@export var tearing_random_sections := true
@export_category("Fragmentation")
@export var fragmentation_enabled := true
@export_range(1, 64, 1) var fragment_count := 5
@export var fragment_size := Vector2(18, 8)
@export_range(0.0, 1.0, 0.05) var horizontal_fragment_probability := 0.7
@export_range(0.0, 1.0, 0.05) var vertical_fragment_probability := 0.45
@export_range(0.0, 100.0, 1.0) var fragment_max_separation := 18.0
@export_range(0.0, 1.0, 0.05) var fragment_opacity := 0.62
@export_range(0.0, 20.0, 0.1) var fragment_speed := 3.0
@export_range(0.02, 2.0, 0.01) var reconstruction_duration := 0.2
@export_category("Ghosting")
@export var ghosting_enabled := true
@export_range(0, 8, 1) var ghost_copy_count := 2
@export var ghost_offset := Vector2(4, -2)
@export_range(0.0, 30.0, 0.5) var ghost_offset_randomness := 3.0
@export_range(0.0, 1.0, 0.05) var ghost_opacity := 0.24
@export_range(0.5, 6.0, 0.5) var ghost_outline_thickness := 1.0
@export_category("Shivering")
@export var shivering_enabled := true
@export_range(0.0, 20.0, 0.5) var shiver_horizontal_intensity := 2.0
@export_range(0.0, 20.0, 0.5) var shiver_vertical_intensity := 1.0
@export_range(0.1, 20.0, 0.1) var shiver_frequency := 3.0
@export_range(0.0, 1.0, 0.05) var shiver_pause_probability := 0.6
@export_category("Flickering")
@export var flickering_enabled := true
@export_range(0.0, 1.0, 0.05) var minimum_brightness := 0.55
@export_range(0.0, 1.0, 0.05) var maximum_brightness := 1.0
@export_range(0.1, 30.0, 0.1) var flicker_speed := 5.0
@export_range(0.0, 1.0, 0.05) var flicker_probability_control := 0.2
@export_range(0.0, 1.0, 0.05) var blackout_probability := 0.03
@export_range(0.1, 12.0, 0.1) var brightness_recovery_speed := 4.0
@export_category("Animation")
@export var animation_enabled := true
@export_range(0.1, 4.0, 0.1) var animation_speed_multiplier := 1.0
@export_category("Randomization")
@export var randomize_intervals := true
@export var randomize_effect_intensity := true
@export var randomize_effect_combinations := true
@export var fake_style: FakeStyle = FakeStyle.FLICKERING
@export var block_size := Vector2(112, 28)
@export_range(0.0, 1.0, 0.05) var glitch_intensity := 0.45
@export_range(0.0, 1.0, 0.05) var flicker_frequency := 0.25
@export_range(0.0, 24.0, 1.0) var movement_amplitude := 5.0
@export_range(0.1, 4.0, 0.1) var animation_speed := 1.0
@export_range(0.0, 1.0, 0.05) var fragmentation_probability := 0.35
@export_range(0.0, 1.0, 0.05) var pulse_intensity := 0.18
@export_range(0.0, 1.0, 0.05) var randomization_strength := 0.7
@export_range(0.0, 1.0, 0.05) var tear_probability := 0.5
@export_range(1, 8, 1) var tear_sections := 4
@export_range(0, 4, 1) var ghost_copies := 2
var phase := 0.0
var seed_value := 0.0
var rng := RandomNumberGenerator.new()
var glitch_clock := 0.0
var glitch_remaining := 0.0
var glitch_active := false

func _ready() -> void:
	if effect_profile != null:
		_apply_profile()
	seed_value = float(random_seed if use_deterministic_randomization else abs(hash(get_path()))) * 0.000017
	rng.seed = abs(hash(str(random_seed) + str(get_path())))
	glitch_clock = rng.randf_range(tearing_min_interval, tearing_max_interval)
	add_to_group("visual_effect_objects")
	queue_redraw()

func _process(delta: float) -> void:
	var manager := get_tree().get_first_node_in_group("visual_effects_manager") as IdiotEffectsManager
	var global_speed := manager.get_animation_speed() if manager != null else 1.0
	if preview_paused or not effects_enabled or global_speed <= 0.0:
		queue_redraw()
		return
	phase += delta * animation_speed * animation_speed_multiplier * global_speed
	if preview_glitch or preview_tearing:
		glitch_active = true
		glitch_remaining = tearing_duration
		preview_glitch = false
		preview_tearing = false
	if preview_fragmentation:
		glitch_active = true
		glitch_remaining = maxf(glitch_remaining, reconstruction_duration)
		preview_fragmentation = false
	if preview_ghosting:
		glitch_active = true
		glitch_remaining = maxf(glitch_remaining, 0.25)
		preview_ghosting = false
	if tearing_enabled:
		if glitch_active:
			glitch_remaining -= delta
			if glitch_remaining <= 0.0:
				glitch_active = false
		else:
			glitch_clock -= delta
			if glitch_clock <= 0.0:
				glitch_clock = rng.randf_range(tearing_min_interval, tearing_max_interval)
				if rng.randf() <= tearing_trigger_probability:
					glitch_active = true
					glitch_remaining = rng.randf_range(tearing_duration * 0.7, tearing_duration * 1.4)
	queue_redraw()

func _apply_profile() -> void:
	var p := effect_profile
	effects_enabled = p.effects_enabled
	if p.preset != IdiotVisualEffectProfile.Preset.CUSTOM:
		p.apply_preset(p.preset)
	tearing_enabled = p.tearing_enabled
	tearing_min_interval = p.tearing_min_interval
	tearing_max_interval = p.tearing_max_interval
	tearing_trigger_probability = p.tearing_probability
	tearing_section_count = p.tearing_sections
	tearing_min_section_height = p.tearing_min_section_height
	tearing_max_section_height = p.tearing_max_section_height
	tearing_min_displacement = p.tearing_min_displacement
	tearing_max_displacement = p.tearing_max_displacement
	tearing_duration = p.tearing_duration
	tearing_recovery_speed = p.tearing_recovery_speed
	tearing_opacity = p.tearing_opacity
	fragmentation_enabled = p.fragmentation_enabled
	fragment_count = p.fragment_count
	fragment_size = p.fragment_size
	fragment_max_separation = p.fragment_max_separation
	fragment_opacity = p.fragment_opacity
	fragment_speed = p.fragment_speed
	reconstruction_duration = p.reconstruction_duration
	ghosting_enabled = p.ghosting_enabled
	ghost_copy_count = p.ghost_copies
	ghost_offset = p.ghost_offset
	ghost_offset_randomness = p.ghost_offset_randomness
	ghost_opacity = p.ghost_opacity
	ghost_outline_thickness = p.ghost_outline_thickness
	shivering_enabled = p.shivering_enabled
	shiver_horizontal_intensity = p.shiver_horizontal_intensity
	shiver_vertical_intensity = p.shiver_vertical_intensity
	shiver_frequency = p.shiver_frequency
	shiver_pause_probability = p.shiver_pause_probability
	minimum_brightness = p.minimum_brightness
	maximum_brightness = p.maximum_brightness
	flicker_speed = p.flicker_speed
	flicker_probability_control = p.flicker_probability
	blackout_probability = p.random_blackout_probability
	brightness_recovery_speed = p.brightness_recovery_speed
	animation_enabled = p.animation_enabled
	animation_speed_multiplier = p.animation_speed
	randomize_intervals = p.randomize_intervals
	randomize_effect_intensity = p.randomize_intensity
	randomize_effect_combinations = p.randomize_combinations
	random_seed = p.random_seed
	use_deterministic_randomization = p.use_deterministic_randomization

func reset_effect_preview() -> void:
	preview_paused = false
	preview_glitch = false
	preview_fragmentation = false
	preview_ghosting = false
	preview_tearing = false
	glitch_active = false
	glitch_remaining = 0.0

func _event_value(speed: float, offset: float) -> float:
	return 0.5 + 0.5 * sin(phase * speed + seed_value + offset)

func _is_corrupting() -> bool:
	return glitch_active or preview_glitch

func _draw() -> void:
	var wave := sin(phase * (0.65 + fmod(seed_value, 0.4)) + seed_value)
	var jitter := sin(phase * (shiver_frequency + fmod(seed_value, 1.1)) + 0.7)
	var offset := Vector2.ZERO
	var manager := get_tree().get_first_node_in_group("visual_effects_manager") as IdiotEffectsManager
	var intensity := manager.get_intensity() if manager != null else 1.0
	var alpha := 0.52 * clampf(maximum_brightness * intensity, 0.0, 1.0)
	var pulse := lerpf(minimum_brightness, maximum_brightness, 0.5 + 0.5 * sin(phase * flicker_speed + seed_value))
	if not shivering_enabled:
		jitter = 0.0
	if fake_style == FakeStyle.DISPLACED:
		offset = Vector2(wave, jitter) * movement_amplitude * glitch_intensity * intensity
	elif fake_style == FakeStyle.UNSTABLE:
		offset = Vector2(jitter * shiver_horizontal_intensity, wave * shiver_vertical_intensity) * glitch_intensity * intensity
	elif fake_style == FakeStyle.FLICKERING and _event_value(flicker_speed, 2.0) > (1.0 - flicker_probability_control * 0.28):
		alpha *= 0.12 + 0.7 * flicker_frequency
	if blackout_probability > 0.0 and _event_value(0.4, 6.0) > 1.0 - blackout_probability:
		alpha *= 0.15
	if not flickering_enabled:
		pulse = 1.0

	var size := block_size
	var rect := Rect2(-size * 0.5 + offset, size)
	var dark := Color(0.07, 0.07, 0.07, alpha * 0.82)
	var mid := Color(0.40, 0.40, 0.40, alpha * pulse)
	var light := Color(0.68, 0.68, 0.68, alpha * 0.8)
	draw_rect(rect, dark, true)
	draw_line(rect.position + Vector2(5, 5), rect.position + Vector2(size.x - 5, 5), light, 1.0)
	draw_line(rect.position + Vector2(5, size.y - 5), rect.position + Vector2(size.x * 0.38, size.y - 5), Color(0.24, 0.24, 0.24, alpha), 1.0)

	match fake_style:
		FakeStyle.FRAGMENTED:
			_draw_fragments(rect, size, alpha, light)
		FakeStyle.DUPLICATE:
			_draw_ghosts(rect, alpha)
		FakeStyle.CORRUPTED:
			_draw_corruption(rect, size, alpha, light)

	if tearing_enabled and _is_corrupting() and fake_style != FakeStyle.FLICKERING:
		_draw_torn_sections(rect, size, alpha, light)

func _draw_torn_sections(rect: Rect2, size: Vector2, alpha: float, light: Color) -> void:
	var section_height := clampf(size.y / float(maxi(tearing_section_count, 1)), tearing_min_section_height, tearing_max_section_height)
	for index in range(tearing_section_count):
		var band := Rect2(rect.position + Vector2(0, index * section_height), Vector2(size.x, section_height - 1.0))
		var direction := -1.0 if index % 2 == 0 else 1.0
		if tearing_direction == Direction.LEFT:
			direction = -1.0
		elif tearing_direction == Direction.RIGHT:
			direction = 1.0
		var band_offset := direction * lerpf(tearing_min_displacement, tearing_max_displacement, _event_value(3.0 + index, index)) * glitch_intensity
		if index % 3 == 0:
			draw_rect(Rect2(band.position + Vector2(band_offset, 0), band.size), Color(0.13, 0.13, 0.13, alpha * tearing_opacity), true)
		else:
			draw_line(band.position + Vector2(band_offset, 0), band.position + Vector2(size.x * 0.6 + band_offset, 0), light, 1.0)

func _draw_fragments(rect: Rect2, size: Vector2, alpha: float, light: Color) -> void:
	if not fragmentation_enabled:
		return
	for index in range(fragment_count):
		var piece_size := fragment_size
		var piece_offset := Vector2(index * size.x * 0.21, (index % 2) * 2.0)
		var drift := Vector2(sin(phase * fragment_speed + index + seed_value), cos(phase * fragment_speed * 0.77 + index)) * fragment_max_separation * glitch_intensity
		draw_rect(Rect2(rect.position + piece_offset + drift, piece_size), Color(0.58, 0.58, 0.58, alpha * fragment_opacity), true)
		if index % 2 == 0 and _event_value(2.4, index) > 0.72 * fragmentation_probability:
			draw_rect(Rect2(rect.position + piece_offset + drift + Vector2(0, -3), Vector2(piece_size.x * 0.7, 2)), light, true)

func _draw_ghosts(rect: Rect2, alpha: float) -> void:
	if not ghosting_enabled:
		return
	for index in range(ghost_copy_count):
		var ghost := rect
		ghost.position += ghost_offset * float(index + 1) * glitch_intensity
		draw_line(ghost.position, ghost.position + Vector2(ghost.size.x, 0), Color(0.72, 0.72, 0.72, alpha * (ghost_opacity / float(index + 1))), ghost_outline_thickness)

func _draw_corruption(rect: Rect2, size: Vector2, alpha: float, light: Color) -> void:
	if _event_value(1.4, 4.0) > 0.48:
		draw_rect(Rect2(rect.position + Vector2(size.x * 0.18, size.y * 0.35), Vector2(size.x * 0.42, 3)), Color(0.03, 0.03, 0.03, alpha), true)
		draw_rect(Rect2(rect.position + Vector2(-4, size.y * 0.65), Vector2(size.x * 0.22, 2)), light, true)
