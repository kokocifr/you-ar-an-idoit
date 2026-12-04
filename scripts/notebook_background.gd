@tool
extends CanvasLayer

@export_category("Notebook Stripe Field")
@export_range(0.025, 0.25, 0.005) var stripe_spacing := 0.095
@export_range(0.001, 0.04, 0.001) var line_thickness := 0.008
@export_range(0.0, 0.5, 0.01) var rotation_speed := 0.12
@export_range(0.0, 1.0, 0.01) var movement_speed := 0.18
@export_range(0.0, 1.0, 0.01) var randomness_intensity := 0.72
@export_range(0.0, 0.5, 0.01) var curvature_intensity := 0.055
@export_range(1.0, 20.0, 0.5) var transition_smoothness := 6.0
@export_range(0.0, 1.0, 0.01) var secondary_line_amount := 0.24

@onready var surface: ColorRect = $DiagonalStripes

func _ready() -> void:
	_apply_parameters()

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		_apply_parameters()

func _apply_parameters() -> void:
	if not is_instance_valid(surface) or not surface.material:
		return
	var material := surface.material as ShaderMaterial
	if not material:
		return
	material.set_shader_parameter("stripe_spacing", stripe_spacing)
	material.set_shader_parameter("line_thickness", line_thickness)
	material.set_shader_parameter("rotation_speed", rotation_speed)
	material.set_shader_parameter("movement_speed", movement_speed)
	material.set_shader_parameter("randomness_intensity", randomness_intensity)
	material.set_shader_parameter("curvature_intensity", curvature_intensity)
	material.set_shader_parameter("transition_smoothness", transition_smoothness)
	material.set_shader_parameter("secondary_line_amount", secondary_line_amount)
