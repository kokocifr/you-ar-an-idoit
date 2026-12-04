
extends CharacterBody2D
class_name IdiotPlayer

# ==========================================
# HORIZONTAL MOVEMENT
# ==========================================

@export_group("Horizontal Movement")

@export_range(50.0, 500.0, 5.0)
var run_speed: float = 350.0

@export_range(100.0, 3000.0, 50.0)
var acceleration: float = 2000.0

@export_range(100.0, 3000.0, 50.0)
var deceleration: float = 2000.0

@export_range(100.0, 2000.0, 50.0)
var air_acceleration: float = 1800.0

@export_range(0.0, 1.0, 0.05)
var air_control: float = 0.90


# ==========================================
# JUMP
# ==========================================

@export_group("Jump")

@export_range(100.0, 800.0, 10.0)
var jump_speed: float = 700.0

@export_range(500.0, 3000.0, 50.0)
var gravity: float = 1550.0

@export_range(0.1, 1.0, 0.05)
var jump_cut_multiplier: float = 0.5

@export_range(0.0, 0.3, 0.01)
var coyote_time: float = 0.12

@export_range(0.0, 0.3, 0.01)
var jump_buffer_time: float = 0.12

@export_range(200.0, 1500.0, 25.0)
var max_fall_speed: float = 670.0


# ==========================================
# GLIDE
# ==========================================

@export_group("Glide")

@export var glide_enabled: bool = true

@export_range(100.0, 1500.0, 25.0)
var glide_gravity: float = 100.0

@export_range(0.1, 1.0, 0.05)
var glide_speed_multiplier: float = 0.10


# ==========================================
# CONTROLS
# ==========================================

@export_group("Controls")

@export var left_key: Key = KEY_A
@export var right_key: Key = KEY_D
@export var jump_key: Key = KEY_SPACE


# ==========================================
# INTERNAL STATE
# ==========================================

var can_jump: bool = false
var held_inside_block: bool = false

var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var jump_was_held: bool = false


func _ready() -> void:
	add_to_group("players")


func _physics_process(delta: float) -> void:

	if held_inside_block:
		velocity = Vector2.ZERO
		return

	# INPUT

	var direction := (
		float(Input.is_physical_key_pressed(right_key))
		- float(Input.is_physical_key_pressed(left_key))
	)

	var jump_pressed := Input.is_physical_key_pressed(jump_key) and not jump_was_held
	var jump_held := Input.is_physical_key_pressed(jump_key)

	# JUMP BUFFER

	if jump_pressed:
		jump_buffer_timer = jump_buffer_time
	else:
		jump_buffer_timer = maxf(jump_buffer_timer - delta, 0.0)

	# COYOTE TIME

	if is_on_floor():
		coyote_timer = coyote_time
		can_jump = true
	else:
		coyote_timer = maxf(coyote_timer - delta, 0.0)

	# HORIZONTAL MOVEMENT

	var target_speed := direction * run_speed
	var movement_rate: float

	if is_zero_approx(direction):
		movement_rate = deceleration
	elif is_on_floor():
		movement_rate = acceleration
	else:
		movement_rate = air_acceleration * air_control

	velocity.x = move_toward(
		velocity.x,
		target_speed,
		movement_rate * delta
	)

	# JUMP

	if jump_buffer_timer > 0.0 and coyote_timer > 0.0:
		velocity.y = -jump_speed
		jump_buffer_timer = 0.0
		coyote_timer = 0.0
		can_jump = false

	# VARIABLE JUMP HEIGHT

	if jump_was_held and not jump_held:
		if velocity.y < 0.0:
			velocity.y *= jump_cut_multiplier

	# GRAVITY AND GLIDE

	if not is_on_floor():
		var is_gliding := glide_enabled and jump_held and velocity.y > 0.0

		if is_gliding:
			# Approach the glide limit smoothly. The previous implementation
			# hard-clamped velocity before applying gravity, which made the glide
			# feel inconsistent and dependent on the physics step.
			var glide_terminal_speed := max_fall_speed * clampf(glide_speed_multiplier, 0.0, 1.0)
			velocity.y = move_toward(velocity.y, glide_terminal_speed, glide_gravity * delta)
		else:
			velocity.y += gravity * delta
		velocity.y = minf(velocity.y, max_fall_speed)

	else:
		if velocity.y > 0.0:
			velocity.y = 0.0

	# PHYSICS

	move_and_slide()

	# UPDATE INPUT STATE

	jump_was_held = jump_held
