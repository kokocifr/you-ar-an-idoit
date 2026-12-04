@tool
extends Area2D
class_name IdiotSpike

enum SpikeType { PERMANENT, TOGGLE }
enum ToggleGroup { A, B }
enum PatternType { AUTO_IDENTITY, DIAGONAL, DOTS, HORIZONTAL, VERTICAL, CROSSHATCH, CHECKERBOARD, DASHED, BROKEN_DIAGONAL, PIXELS }

@export_category("Spike Identity")
@export var spike_type: SpikeType = SpikeType.PERMANENT
@export var toggle_group: ToggleGroup = ToggleGroup.A

@export_category("Pattern Settings")
@export var use_identity_defaults := true
@export var pattern_type: PatternType = PatternType.AUTO_IDENTITY
@export var surface_color := Color(0.16, 0.16, 0.16, 1.0)
@export var pattern_color := Color(0.52, 0.52, 0.52, 1.0)
@export_range(1.0, 32.0, 0.5) var pattern_scale := 8.0
@export_range(0.03, 1.0, 0.01) var pattern_spacing := 0.28
@export_range(0.005, 0.5, 0.005) var pattern_thickness := 0.08
@export_range(-180.0, 180.0, 1.0) var pattern_rotation := 0.0
@export_range(0.0, 1.0, 0.05) var pattern_opacity := 0.75

@export_category("Pattern Animation")
@export var animation_enabled := true
@export var movement_direction := Vector2(1.0, 0.0)
@export_range(0.0, 4.0, 0.05) var movement_speed := 0.35
@export_range(0.0, 4.0, 0.05) var animation_speed_multiplier := 1.0

@export_category("Glitch Settings")
@export var glitch_enabled := true
@export var synchronized_effect_timing := true
@export var effect_sync_group := ""
@export_range(0.2, 20.0, 0.1) var minimum_interval := 3.0
@export_range(0.2, 30.0, 0.1) var maximum_interval := 8.0
@export_range(0.0, 1.0, 0.05) var glitch_probability := 0.35
@export_range(0.02, 1.0, 0.01) var minimum_duration := 0.08
@export_range(0.02, 2.0, 0.01) var maximum_duration := 0.32
@export_range(0.0, 1.0, 0.05) var glitch_intensity := 0.45
@export var horizontal_displacement_enabled := true
@export var brightness_flicker_enabled := true
@export var rapid_alternation_enabled := true

@export_category("Editor Placement")
@export var snap_in_editor := true
@export_range(1.0, 64.0, 1.0) var editor_grid_size := 4.0

@onready var fill: Polygon2D = $Fill
@onready var outline: Line2D = $Outline
var material_instance: ShaderMaterial
var rng := RandomNumberGenerator.new()
var glitch_timer := 0.0
var glitch_remaining := 0.0
var glitch_elapsed := 0.0
var glitch_duration := 0.0
var glitch_active := false
var current_group := "A"
var glitch_offset := Vector2.ZERO
var glitch_brightness := 1.0
var _editor_identity_signature := ""

func _ready() -> void:
	monitoring = true
	add_to_group("spikes")
	if not Engine.is_editor_hint() and not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)
	if effect_sync_group.is_empty():
		effect_sync_group = _identity_name()
	rng.seed = abs(hash(str(name) + str(position)))
	glitch_timer = rng.randf_range(minimum_interval, maximum_interval)
	if fill.material is ShaderMaterial:
		material_instance = (fill.material as ShaderMaterial).duplicate()
		fill.material = material_instance
	_sync_outline_geometry()
	_apply_pattern_parameters()
	set_active_group("A")
	_editor_identity_signature = _identity_signature()

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		_snap_editor_transform()
		_sync_outline_geometry()
		var editor_signature := _identity_signature()
		if editor_signature != _editor_identity_signature:
			_apply_pattern_parameters()
			set_active_group(current_group)
			_editor_identity_signature = editor_signature
		return
	if not glitch_enabled:
		return
	var manager := get_tree().get_first_node_in_group("visual_effects_manager") as IdiotEffectsManager
	if manager != null and synchronized_effect_timing:
		var synced := manager.is_sync_glitch_active(effect_sync_group)
		if synced and not glitch_active:
			_start_glitch()
		elif not synced and glitch_active:
			_end_glitch()
		return
	if glitch_active:
		glitch_remaining -= delta
		glitch_elapsed += delta
		_update_glitch_visuals()
		if glitch_remaining <= 0.0:
			_end_glitch()
	else:
		glitch_timer -= delta
		if glitch_timer <= 0.0:
			glitch_timer = rng.randf_range(minimum_interval, maximum_interval)
			if rng.randf() <= glitch_probability:
				_start_glitch()

func apply_shared_visual_settings() -> void:
	_apply_pattern_parameters()
	set_active_group(current_group)

func _identity_signature() -> String:
	return "%s|%s|%s" % [spike_type, toggle_group, use_identity_defaults]

func _snap_editor_transform() -> void:
	if not snap_in_editor or editor_grid_size <= 0.0:
		return
	var grid := Vector2(editor_grid_size, editor_grid_size)
	var snapped_position := position.snapped(grid)
	var snapped_rotation := snappedf(rotation, PI * 0.5)
	if position != snapped_position:
		position = snapped_position
	if not is_equal_approx(rotation, snapped_rotation):
		rotation = snapped_rotation

func _identity_name() -> String:
	if spike_type == SpikeType.PERMANENT:
		return "PERMANENT"
	return "GROUP_B" if toggle_group == ToggleGroup.B else "GROUP_A"

func _apply_pattern_parameters() -> void:
	if material_instance == null:
		return
	var identity := _identity_name()
	var manager := get_tree().get_first_node_in_group("visual_effects_manager") as IdiotEffectsManager
	var selected_pattern := _resolved_pattern_type()
	var selected_surface := _identity_surface_color()
	var selected_pattern_color := _identity_pattern_color()
	var selected_scale := pattern_scale
	var selected_spacing := pattern_spacing
	var selected_thickness := pattern_thickness
	var selected_opacity := pattern_opacity
	var selected_speed := movement_speed
	var selected_direction := movement_direction
	var selected_animation_speed := animation_speed_multiplier
	var selected_rotation := pattern_rotation
	var selected_rotation_speed := 0.0
	selected_pattern = 8 if identity == "GROUP_B" else (2 if identity == "PERMANENT" else 0)
	selected_surface = Color.WHITE if identity == "PERMANENT" else Color(0.16, 0.16, 0.16, 1.0)
	selected_pattern_color = Color(0.72, 0.72, 0.72, 1.0) if identity == "PERMANENT" else Color(0.58, 0.58, 0.58, 1.0)
	selected_scale = 8.0
	selected_spacing = 0.28
	selected_thickness = 0.08
	selected_opacity = 0.82
	selected_speed = 0.0 if identity == "PERMANENT" else 0.35
	selected_direction = Vector2.ZERO if identity == "PERMANENT" else Vector2(1.0, 0.0)
	selected_animation_speed = 1.0
	if manager != null and manager.shared_patterns_enabled:
		selected_pattern = manager.get_identity_pattern(identity)
		selected_surface = manager.get_identity_surface(identity)
		selected_pattern_color = manager.get_identity_pattern_color(identity)
		selected_scale = manager.shared_pattern_scale
		selected_spacing = manager.shared_pattern_spacing
		selected_thickness = manager.shared_pattern_thickness
		selected_opacity = manager.shared_pattern_opacity
		selected_speed = manager.get_identity_speed(identity)
		selected_direction = manager.get_identity_direction(identity)
		selected_animation_speed = manager.shared_pattern_animation_speed * manager.get_animation_speed()
		selected_rotation = manager.shared_pattern_rotation
		selected_rotation_speed = manager.shared_pattern_rotation_speed
	material_instance.set_shader_parameter("pattern_type", selected_pattern)
	material_instance.set_shader_parameter("surface_color", selected_surface)
	material_instance.set_shader_parameter("pattern_color", selected_pattern_color)
	material_instance.set_shader_parameter("pattern_scale", selected_scale)
	material_instance.set_shader_parameter("pattern_spacing", selected_spacing)
	material_instance.set_shader_parameter("pattern_thickness", selected_thickness)
	material_instance.set_shader_parameter("pattern_rotation", deg_to_rad(selected_rotation))
	material_instance.set_shader_parameter("pattern_rotation_speed", selected_rotation_speed)
	material_instance.set_shader_parameter("pattern_opacity", selected_opacity)
	material_instance.set_shader_parameter("animation_enabled", animation_enabled)
	material_instance.set_shader_parameter("movement_direction", selected_direction)
	material_instance.set_shader_parameter("movement_speed", selected_speed)
	material_instance.set_shader_parameter("animation_speed_multiplier", selected_animation_speed)
	material_instance.set_shader_parameter("animation_phase", manager.get_identity_phase(identity) if manager != null else 0.0)

func _resolved_pattern_type() -> int:
	if pattern_type != PatternType.AUTO_IDENTITY:
		return pattern_type - 1
	if spike_type == SpikeType.PERMANENT:
		return 2
	return 8 if toggle_group == ToggleGroup.B else 0

func is_dangerous(active_group: String) -> bool:
	if spike_type == SpikeType.PERMANENT:
		return true
	return (toggle_group == ToggleGroup.A and active_group == "A") or (toggle_group == ToggleGroup.B and active_group == "B")

func set_active_group(group: String) -> void:
	current_group = group
	var active := is_dangerous(group)
	if material_instance != null:
		var manager := get_tree().get_first_node_in_group("visual_effects_manager") as IdiotEffectsManager
		var alpha := (manager.shared_solid_opacity if manager != null else 1.0) if active else (manager.shared_inactive_opacity if manager != null else 0.14)
		var surface := _identity_surface_color()
		var pattern := _identity_pattern_color()
		if manager != null and manager.shared_patterns_enabled:
			surface = manager.get_identity_surface(_identity_name())
			pattern = manager.get_identity_pattern_color(_identity_name())
		material_instance.set_shader_parameter("surface_color", Color(surface.r, surface.g, surface.b, alpha))
		material_instance.set_shader_parameter("pattern_color", Color(pattern.r, pattern.g, pattern.b, alpha))
	_apply_glitch_brightness()
	var manager := get_tree().get_first_node_in_group("visual_effects_manager") as IdiotEffectsManager
	outline.visible = manager.shared_outlines_enabled if manager != null else true
	outline.width = manager.shared_outline_width if manager != null else 2.0
	var outline_color := manager.shared_outline_color if manager != null else Color(0.02, 0.02, 0.02, 1.0)
	outline.default_color = Color(outline_color.r, outline_color.g, outline_color.b, outline_color.a if active else outline_color.a * 0.35)
	_sync_outline_geometry()

func _sync_outline_geometry() -> void:
	if outline == null:
		return
	var corners := PackedVector2Array([
		Vector2(-20.0, 14.0),
		Vector2(0.0, -14.0),
		Vector2(20.0, 14.0),
		Vector2(-20.0, 14.0)
	])
	var transformed := PackedVector2Array()
	for corner in corners:
		transformed.append(global_transform * corner)
	outline.position = Vector2.ZERO
	outline.rotation = 0.0
	outline.scale = Vector2.ONE
	outline.points = transformed

func _identity_surface_color() -> Color:
	if use_identity_defaults and pattern_type == PatternType.AUTO_IDENTITY:
		if spike_type == SpikeType.PERMANENT: return Color.WHITE
		if toggle_group == ToggleGroup.B: return Color(0.16, 0.16, 0.16, 1.0)
		return Color(0.16, 0.16, 0.16, 1.0)
	return surface_color

func _identity_pattern_color() -> Color:
	if use_identity_defaults and pattern_type == PatternType.AUTO_IDENTITY:
		if spike_type == SpikeType.PERMANENT: return Color(0.72, 0.72, 0.72, 1.0)
		if toggle_group == ToggleGroup.B: return Color(0.58, 0.58, 0.58, 1.0)
		return Color(0.58, 0.58, 0.58, 1.0)
	return pattern_color

func _start_glitch() -> void:
	glitch_active = true
	glitch_elapsed = 0.0
	var manager := get_tree().get_first_node_in_group("visual_effects_manager") as IdiotEffectsManager
	glitch_duration = manager.shared_glitch_duration if manager != null else rng.randf_range(minimum_duration, maximum_duration)
	glitch_remaining = glitch_duration
	_update_glitch_visuals()

func _update_glitch_visuals() -> void:
	var manager := get_tree().get_first_node_in_group("visual_effects_manager") as IdiotEffectsManager
	var tearing_scale := manager.channel_intensity("tearing") if manager != null else 1.0
	var flicker_scale := manager.channel_intensity("flickering") if manager != null else 1.0
	var shared_intensity := manager.shared_glitch_intensity * manager.get_intensity() if manager != null else 1.0
	var progress := clampf(glitch_elapsed / maxf(glitch_duration, 0.001), 0.0, 1.0)
	var envelope := sin(progress * PI)
	glitch_offset = Vector2.ZERO
	if horizontal_displacement_enabled and tearing_scale > 0.0:
		glitch_offset.x = rng.randf_range(-5.0, 5.0) * shared_intensity * tearing_scale * envelope
	if brightness_flicker_enabled:
		glitch_brightness = manager.shared_glitch_brightness * flicker_scale if manager != null else (0.65 + rng.randf() * 0.45) * flicker_scale
	else:
		glitch_brightness = 1.0
	fill.position = glitch_offset
	_apply_glitch_brightness()

func _apply_glitch_brightness() -> void:
	if material_instance != null:
		var manager := get_tree().get_first_node_in_group("visual_effects_manager") as IdiotEffectsManager
		var global_brightness := manager.global_brightness if manager != null else 1.0
		material_instance.set_shader_parameter("brightness", glitch_brightness * global_brightness)

func _end_glitch() -> void:
	glitch_active = false
	glitch_remaining = 0.0
	glitch_elapsed = 0.0
	glitch_offset = Vector2.ZERO
	glitch_brightness = 1.0
	fill.position = Vector2.ZERO
	_apply_glitch_brightness()

func _on_body_entered(body: Node2D) -> void:
	if body is IdiotPlayer:
		get_tree().call_group("game", "on_spike_hit", self)
