@tool
extends Resource
class_name IdiotVisualEffectProfile

enum Preset { CUSTOM, STATIC, UNSTABLE, CORRUPTED, SEVERE, EATEOT_INSPIRED }
enum Direction { BOTH, LEFT, RIGHT, RANDOM }

@export_category("General")
@export var effects_enabled := true
@export var preset: Preset = Preset.CUSTOM
@export_range(0, 100, 1) var priority := 50

@export_category("Horizontal Tearing")
@export var tearing_enabled := true
@export_range(0.1, 30.0, 0.1) var tearing_min_interval := 3.0
@export_range(0.1, 30.0, 0.1) var tearing_max_interval := 8.0
@export_range(0.0, 1.0, 0.05) var tearing_probability := 0.35
@export_range(1, 16, 1) var tearing_sections := 5
@export_range(2.0, 100.0, 1.0) var tearing_min_section_height := 8.0
@export_range(2.0, 160.0, 1.0) var tearing_max_section_height := 36.0
@export_range(0.0, 40.0, 1.0) var tearing_min_displacement := 2.0
@export_range(0.0, 80.0, 1.0) var tearing_max_displacement := 12.0
@export var tearing_direction: Direction = Direction.BOTH
@export_range(0.02, 2.0, 0.01) var tearing_duration := 0.22
@export_range(0.1, 12.0, 0.1) var tearing_recovery_speed := 4.0
@export_range(0.0, 1.0, 0.05) var tearing_opacity := 0.55
@export var tearing_random_sections := true

@export_category("Fragmentation")
@export var fragmentation_enabled := true
@export_range(1, 64, 1) var fragment_count := 12
@export var fragment_size := Vector2(8, 5)
@export_range(0.0, 1.0, 0.05) var horizontal_fragment_probability := 0.7
@export_range(0.0, 1.0, 0.05) var vertical_fragment_probability := 0.45
@export var random_rectangular_fragments := true
@export_range(0.0, 100.0, 1.0) var fragment_max_separation := 18.0
@export var fragment_direction := Vector2(1, 0)
@export_range(0.0, 20.0, 0.1) var fragment_speed := 3.0
@export_range(0.0, 1.0, 0.05) var fragment_opacity := 0.55
@export_range(0.02, 2.0, 0.01) var fragment_lifetime := 0.24
@export_range(0.02, 2.0, 0.01) var reconstruction_duration := 0.2
@export_enum("Instant snap", "Sequential", "Reverse", "Gradual opacity") var reconstruction_style := 0

@export_category("Ghosting")
@export var ghosting_enabled := true
@export_range(0, 8, 1) var ghost_copies := 2
@export var ghost_offset := Vector2(5, -2)
@export_range(0.0, 30.0, 0.5) var ghost_offset_randomness := 3.0
@export_range(0.0, 1.0, 0.05) var ghost_opacity := 0.24
@export_range(0.02, 2.0, 0.01) var ghost_lifetime := 0.3
@export_range(0.1, 12.0, 0.1) var ghost_fade_speed := 4.0
@export_range(0.5, 6.0, 0.5) var ghost_outline_thickness := 1.0
@export var ghost_direction := Vector2(1, 0)
@export var ghosts_before_original := false

@export_category("Shivering")
@export var shivering_enabled := true
@export_range(0.0, 20.0, 0.5) var shiver_horizontal_intensity := 2.0
@export_range(0.0, 20.0, 0.5) var shiver_vertical_intensity := 1.0
@export_range(0.0, 20.0, 0.5) var shiver_rotation_intensity := 0.0
@export_range(0.0, 0.3, 0.01) var shiver_scale_intensity := 0.02
@export_range(0.1, 20.0, 0.1) var shiver_frequency := 3.0
@export_range(0.02, 1.0, 0.01) var shiver_duration := 0.16
@export_range(0.0, 1.0, 0.05) var shiver_pause_probability := 0.6
@export_range(0.0, 1.0, 0.05) var shiver_smoothness := 0.7
@export_range(0.0, 1.0, 0.05) var shiver_noise_intensity := 0.4

@export_category("Flickering")
@export var flickering_enabled := true
@export_range(0.0, 1.0, 0.05) var minimum_brightness := 0.55
@export_range(0.0, 1.0, 0.05) var maximum_brightness := 1.0
@export_range(0.1, 30.0, 0.1) var flicker_speed := 5.0
@export_range(0.0, 1.0, 0.05) var flicker_probability := 0.2
@export_range(0.02, 2.0, 0.01) var flicker_duration := 0.16
@export_range(0.0, 1.0, 0.05) var random_blackout_probability := 0.03
@export_range(0.02, 2.0, 0.01) var blackout_duration := 0.12
@export_range(0.0, 1.0, 0.05) var double_pulse_probability := 0.12
@export_range(0.1, 12.0, 0.1) var brightness_recovery_speed := 4.0
@export_range(0.0, 1.0, 0.05) var independent_opacity := 1.0

@export_category("Animation")
@export var animation_enabled := true
@export_range(0.0, 4.0, 0.05) var animation_speed := 1.0
@export var pause_preview := false

@export_category("Randomization")
@export var random_seed := 1
@export var randomize_on_scene_start := true
@export var randomize_intervals := true
@export var randomize_intensity := true
@export var randomize_combinations := true
@export_range(0.1, 30.0, 0.1) var minimum_effect_frequency := 2.0
@export_range(0.1, 60.0, 0.1) var maximum_effect_frequency := 10.0
@export var use_deterministic_randomization := true

@export_category("Advanced")
@export var allow_simultaneous_effects := true
@export_range(0, 100, 1) var effect_priority := 50

func apply_preset(value: Preset) -> void:
	preset = value
	match value:
		Preset.STATIC:
			tearing_probability = 0.08
			fragmentation_enabled = false
			ghost_copies = 0
			shiver_frequency = 1.0
			flicker_probability = 0.1
		Preset.UNSTABLE:
			tearing_probability = 0.3
			fragmentation_enabled = true
			fragment_count = 6
			ghost_copies = 1
			shiver_frequency = 3.0
		Preset.CORRUPTED:
			tearing_probability = 0.65
			fragment_count = 16
			ghost_copies = 3
			flicker_probability = 0.4
		Preset.SEVERE:
			tearing_probability = 0.9
			fragment_count = 28
			ghost_copies = 5
			tearing_max_displacement = 32.0
			flicker_probability = 0.7
		Preset.EATEOT_INSPIRED:
			tearing_probability = 0.42
			fragment_count = 10
			ghost_copies = 2
			shiver_pause_probability = 0.82
			flicker_probability = 0.28
