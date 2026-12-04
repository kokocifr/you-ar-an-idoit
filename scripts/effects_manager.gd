@tool
extends Node
class_name IdiotEffectsManager

enum Preset { CUSTOM, STATIC, UNSTABLE, CORRUPTED, SEVERE, EATEOT_INSPIRED }
@export_category("Global Effects Manager")
@export var master_effects_enabled := true
@export_range(0.0, 3.0, 0.05) var global_intensity_multiplier := 1.0
@export_range(0.0, 3.0, 0.05) var global_glitch_frequency := 1.0
@export_range(0.0, 3.0, 0.05) var global_animation_speed := 1.0
@export_range(0.0, 2.0, 0.05) var global_brightness := 1.0
@export_range(1, 64, 1) var maximum_simultaneous_glitch_events := 8
@export var global_effect_preset: Preset = Preset.CUSTOM
@export var pause_all_effects := false

@export_category("Shared Identity Patterns")
@export var shared_patterns_enabled := true
@export_range(1.0, 32.0, 0.5) var shared_pattern_scale := 8.0
@export_range(0.03, 1.0, 0.01) var shared_pattern_spacing := 0.28
@export_range(0.005, 0.5, 0.005) var shared_pattern_thickness := 0.08
@export_range(0.0, 1.0, 0.05) var shared_pattern_opacity := 1.0
@export_range(-180.0, 180.0, 1.0) var shared_pattern_rotation := 0.0
@export_range(-360.0, 360.0, 1.0) var shared_pattern_rotation_speed := 18.0
@export_range(0.0, 1.0, 0.01) var shared_inactive_opacity := 0.14
@export_range(0.0, 1.0, 0.01) var shared_solid_opacity := 1.0
@export var shared_outlines_enabled := true
@export_range(0.5, 8.0, 0.5) var shared_outline_width := 2.0
@export var shared_outline_color := Color(0.02, 0.02, 0.02, 1.0)
@export_range(0.0, 4.0, 0.01) var permanent_pattern_speed := 0.0
@export_range(0.0, 4.0, 0.01) var group_a_pattern_speed := 0.35
@export_range(0.0, 4.0, 0.01) var group_b_pattern_speed := 0.35
@export_range(0.0, 4.0, 0.01) var shared_pattern_animation_speed := 1.0
@export var permanent_surface_color := Color(1.0, 1.0, 1.0, 1.0)
@export var permanent_pattern_color := Color(0.72, 0.72, 0.72, 1.0)
@export var group_a_surface_color := Color(0.16, 0.16, 0.16, 1.0)
@export var group_a_pattern_color := Color(0.58, 0.58, 0.58, 1.0)
@export var group_b_surface_color := Color(0.16, 0.16, 0.16, 1.0)
@export var group_b_pattern_color := Color(0.58, 0.58, 0.58, 1.0)

@export_category("Shared Glitch Timing")
@export var shared_glitches_enabled := true
@export_range(1.0, 30.0, 0.1) var shared_glitch_cycle_length := 5.0
@export_range(0.02, 2.0, 0.01) var shared_glitch_duration := 0.22
@export_range(0.0, 3.0, 0.05) var shared_glitch_intensity := 0.45
@export_range(0.0, 3.0, 0.05) var shared_glitch_brightness := 1.0
@export_range(0.0, 20.0, 0.1) var shared_glitch_displacement := 6.0

@export_category("Global Effect Channels")
@export var tearing_enabled := true
@export_range(0.0, 3.0, 0.05) var tearing_intensity := 1.0
@export var fragmentation_enabled := true
@export_range(0.0, 3.0, 0.05) var fragmentation_intensity := 1.0
@export var ghosting_enabled := true
@export_range(0.0, 3.0, 0.05) var ghosting_intensity := 1.0
@export var shivering_enabled := true
@export_range(0.0, 3.0, 0.05) var shivering_intensity := 1.0
@export var flickering_enabled := true
@export_range(0.0, 3.0, 0.05) var flickering_intensity := 1.0

var sync_clock := 0.0
var _last_shared_signature := ""

func _ready() -> void:
	add_to_group("visual_effects_manager")
	_apply_global_preset()

func _process(delta: float) -> void:
	if master_effects_enabled and not pause_all_effects:
		sync_clock += delta * maxf(global_animation_speed, 0.0)
	var signature := _shared_signature()
	if signature != _last_shared_signature:
		_last_shared_signature = signature
		refresh_shared_visuals()

func _shared_signature() -> String:
	# Build this incrementally instead of using a fixed number of %s slots.
	# The live Inspector calls this every frame, so a mismatch here repeatedly
	# reports an error and prevents shared settings from refreshing reliably.
	var values := PackedStringArray()
	values.append(str(shared_pattern_scale))
	values.append(str(shared_pattern_spacing))
	values.append(str(shared_pattern_thickness))
	values.append(str(shared_pattern_opacity))
	values.append(str(shared_pattern_rotation))
	values.append(str(shared_pattern_rotation_speed))
	values.append(str(group_a_pattern_speed))
	values.append(str(group_b_pattern_speed))
	values.append(str(shared_inactive_opacity))
	values.append(str(shared_solid_opacity))
	values.append(str(shared_outlines_enabled))
	values.append(str(shared_outline_width))
	values.append(str(shared_outline_color))
	values.append(str(shared_glitch_intensity))
	values.append(str(global_animation_speed))
	values.append(str(global_brightness))
	return String("|").join(values)

func refresh_shared_visuals() -> void:
	for object in get_tree().get_nodes_in_group("gameplay_blocks"):
		if object.has_method("apply_shared_visual_settings"):
			object.apply_shared_visual_settings()
	for object in get_tree().get_nodes_in_group("spikes"):
		if object.has_method("apply_shared_visual_settings"):
			object.apply_shared_visual_settings()

func _apply_global_preset() -> void:
	match global_effect_preset:
		Preset.STATIC:
			global_intensity_multiplier = 0.35
			global_glitch_frequency = 0.35
			global_animation_speed = 0.65
		Preset.UNSTABLE:
			global_intensity_multiplier = 0.8
			global_glitch_frequency = 0.8
			global_animation_speed = 0.9
		Preset.CORRUPTED:
			global_intensity_multiplier = 1.2
			global_glitch_frequency = 1.25
			global_animation_speed = 1.1
		Preset.SEVERE:
			global_intensity_multiplier = 1.7
			global_glitch_frequency = 1.8
			global_animation_speed = 1.35
		Preset.EATEOT_INSPIRED:
			global_intensity_multiplier = 0.9
			global_glitch_frequency = 0.7
			global_animation_speed = 0.75

func get_intensity() -> float:
	return global_intensity_multiplier if master_effects_enabled and not pause_all_effects else 0.0

func get_animation_speed() -> float:
	return global_animation_speed if master_effects_enabled and not pause_all_effects else 0.0

func get_identity_pattern(identity: String) -> int:
	if identity == "GROUP_B":
		return 8 # reverse diagonal
	if identity == "PERMANENT":
		return 2 # horizontal, but permanent surfaces are white
	return 0 # diagonal

func get_identity_surface(identity: String) -> Color:
	if identity == "PERMANENT":
		return permanent_surface_color
	if identity == "GROUP_B":
		return group_b_surface_color
	return group_a_surface_color

func get_identity_pattern_color(identity: String) -> Color:
	if identity == "PERMANENT":
		return permanent_pattern_color
	if identity == "GROUP_B":
		return group_b_pattern_color
	return group_a_pattern_color

func get_identity_speed(identity: String) -> float:
	if identity == "PERMANENT":
		return permanent_pattern_speed
	if identity == "GROUP_B":
		return group_b_pattern_speed
	return group_a_pattern_speed

func get_identity_direction(identity: String) -> Vector2:
	if identity == "GROUP_B":
		return Vector2(1.0, 0.0)
	if identity == "PERMANENT":
		return Vector2(0.0, 0.0)
	return Vector2(1.0, 0.0)

func get_identity_phase(_identity: String) -> float:
	# All instances of an identity use the same UV phase so overlapping
	# surfaces remain visually continuous.
	return 0.0

func channel_enabled(channel: String) -> bool:
	if not master_effects_enabled or pause_all_effects:
		return false
	match channel:
		"tearing": return tearing_enabled
		"fragmentation": return fragmentation_enabled
		"ghosting": return ghosting_enabled
		"shivering": return shivering_enabled
		"flickering": return flickering_enabled
		_: return true

func channel_intensity(channel: String) -> float:
	if not channel_enabled(channel):
		return 0.0
	match channel:
		"tearing": return tearing_intensity
		"fragmentation": return fragmentation_intensity
		"ghosting": return ghosting_intensity
		"shivering": return shivering_intensity
		"flickering": return flickering_intensity
		_: return 1.0

func is_sync_glitch_active(identity: String) -> bool:
	if not master_effects_enabled or pause_all_effects or not shared_glitches_enabled or identity.is_empty():
		return false
	# One shared phase per visual identity means adjacent walls and hazards
	# with the same identity glitch together, with no per-node drift.
	var cycle_length := maxf(shared_glitch_cycle_length, 0.1)
	var duration := clampf(shared_glitch_duration, 0.02, cycle_length)
	var identity_phase := float(abs(hash(identity)) % 1000) * 0.0001
	var phase := fmod(sync_clock * maxf(global_glitch_frequency, 0.0) + identity_phase, cycle_length)
	return phase >= cycle_length - duration

func reset_all_effects() -> void:
	for object in get_tree().get_nodes_in_group("visual_effect_objects"):
		if object.has_method("reset_effect_preview"):
			object.reset_effect_preview()
