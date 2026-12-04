extends Node2D

const PLAYER_SCENE := preload("res://scenes/player/player.tscn")
const DEATH_EFFECT_SCENE := preload("res://scenes/effects/death_effect.tscn")
const LEVELS := {
	Vector2i(1, 1): "res://scenes/levels/level_01.tscn", Vector2i(1, 2): "res://scenes/levels/level_02.tscn",
	Vector2i(1, 3): "res://scenes/levels/level_03.tscn", Vector2i(1, 4): "res://scenes/levels/level_04.tscn",
	Vector2i(1, 5): "res://scenes/levels/level_05.tscn", Vector2i(1, 6): "res://scenes/levels/level_06.tscn",
	Vector2i(1, 7): "res://scenes/levels/level_07.tscn", Vector2i(1, 8): "res://scenes/levels/level_08.tscn",
	Vector2i(1, 9): "res://scenes/levels/level_09.tscn", Vector2i(1, 10): "res://scenes/levels/level_10.tscn"
}
@export var timer_seconds := 79.0
@export var death_respawn_delay := 0.85
@onready var level_root: Node2D = $LevelRoot
@onready var effects_root: Node2D = $Effects
@onready var visual_effects: IdiotVisualEffects = $VisualEffects
@onready var music_player: IdiotMusicPlayer = $Music
@onready var hud: Label = $UI/HUD
@onready var main_menu: IdiotMainMenu = $MenuLayer/MainMenu
@onready var menu_transition: IdiotMenuTransition = $TransitionLayer/MenuTransition
var active_group := "A"
var current_level := Vector2i(1, 1)
var current_scene: IdiotLevel
var player: IdiotPlayer
var time_left := 79.0
var dying := false
var death_timer := 0.0
var death_position := Vector2.ZERO
var death_reason := ""
var reset_in_progress := false
var level_transition_in_progress := false
var level_set_complete := false
var level_load_queued := false
var queued_level := Vector2i.ZERO
var active_death_effect: IdiotDeathEffect
var gameplay_started := false
var menu_transition_tween: Tween

func _ready() -> void:
	add_to_group("game")
	load_level(current_level)
	gameplay_started = false

func start_gameplay() -> void:
	gameplay_started = true
	if is_instance_valid(player):
		player.visible = true
	time_left = timer_seconds
	music_player.play()

func begin_menu_transition() -> void:
	if gameplay_started or reset_in_progress or not is_instance_valid(player):
		return

	main_menu.set_process(false)
	main_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	player.visible = true

	# Keep the real player hidden while its silhouette is reconstructed by
	# fragments. The world itself starts transparent and fades in separately.
	var visual := player.get_node_or_null("Visual") as CanvasItem
	if visual != null:
		visual.modulate.a = 0.0

	_set_gameplay_transition_alpha(0.0)
	menu_transition.gameplay_revealed.connect(_reveal_gameplay_for_transition, CONNECT_ONE_SHOT)
	menu_transition.finished.connect(_finish_menu_transition, CONNECT_ONE_SHOT)

	# MenuTransition is a CanvasLayer Control. Convert the actual polygon
	# vertices through world -> viewport coordinates so fragments target the
	# real character silhouette even if the camera/canvas transform changes.
	var silhouette_points: Array[Vector2] = []
	if visual is Polygon2D:
		var polygon_visual := visual as Polygon2D
		var canvas_transform := get_viewport().get_canvas_transform()
		for local_point in polygon_visual.polygon:
			silhouette_points.append(canvas_transform * polygon_visual.to_global(local_point))

	var spawn_on_screen := get_viewport().get_canvas_transform() * player.global_position
	menu_transition.begin(spawn_on_screen, silhouette_points)


func _set_gameplay_transition_alpha(alpha: float) -> void:
	alpha = clampf(alpha, 0.0, 1.0)
	var background := get_node_or_null("Background") as CanvasItem
	if background != null:
		var color := background.modulate
		color.a = alpha
		background.modulate = color

	var root_color := level_root.modulate
	root_color.a = alpha
	level_root.modulate = root_color

	var hud_color := hud.modulate
	hud_color.a = alpha
	hud.modulate = hud_color


func _reveal_gameplay_for_transition() -> void:
	# Reveal the actual loaded level while fragments are still assembling.
	# Only the world fades in; there is no opaque full-screen fade overlay.
	gameplay_started = true
	main_menu.hide()
	main_menu.modulate.a = 1.0

	if menu_transition_tween and menu_transition_tween.is_running():
		menu_transition_tween.kill()

	menu_transition_tween = create_tween()
	menu_transition_tween.set_parallel(true)
	menu_transition_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	var background := get_node_or_null("Background") as CanvasItem
	if background != null:
		menu_transition_tween.tween_property(background, "modulate:a", 1.0, 0.95)
	menu_transition_tween.tween_property(level_root, "modulate:a", 1.0, 1.15)
	menu_transition_tween.tween_property(hud, "modulate:a", 1.0, 0.65)

	# The actual player polygon fades in only as the incoming fragments begin
	# reaching their silhouette positions.
	if is_instance_valid(player):
		var visual := player.get_node_or_null("Visual") as CanvasItem
		if visual != null:
			menu_transition_tween.tween_property(visual, "modulate:a", 1.0, 0.75).set_delay(0.72)

	music_player.play()


func _finish_menu_transition() -> void:
	if is_instance_valid(player):
		player.visible = true
		player.set_physics_process(true)
	time_left = timer_seconds
	music_player.play()

func load_level(id: Vector2i) -> void:
	if reset_in_progress:
		return
	if not LEVELS.has(id):
		return
	reset_in_progress = true
	_clear_death_effects()
	level_set_complete = false
	dying = false
	death_timer = 0.0
	# A queued free is too late here: the next level would be instantiated
	# while the old physics bodies still exist. Free both runtime roots
	# synchronously, then create exactly one fresh level and one fresh player.
	if is_instance_valid(player):
		player.set_physics_process(false)
		player.free()
		player = null
	if is_instance_valid(current_scene):
		current_scene.free()
		current_scene = null
	for child in level_root.get_children():
		if is_instance_valid(child):
			child.free()
	var path: String = LEVELS.get(id, "res://scenes/levels/level_01.tscn")
	current_scene = load(path).instantiate()
	level_root.add_child(current_scene)
	player = PLAYER_SCENE.instantiate()
	player.position = current_scene.get_spawn().position
	level_root.add_child(player)
	current_level = id
	active_group = "A"
	time_left = timer_seconds
	music_player.play()
	_refresh_objects()
	current_scene.get_finish().level_finished.connect(_on_level_finished)
	visual_effects.trigger_respawn()
	reset_in_progress = false

func request_level_load(id: Vector2i) -> void:
	if level_load_queued or reset_in_progress or not LEVELS.has(id):
		return
	level_load_queued = true
	queued_level = id
	call_deferred("_perform_queued_level_load")

func _perform_queued_level_load() -> void:
	if not level_load_queued:
		return
	level_load_queued = false
	load_level(queued_level)
	level_transition_in_progress = false

func _unhandled_input(event: InputEvent) -> void:
	if not gameplay_started:
		return
	if not dying and not reset_in_progress and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_SPACE:
		active_group = "B" if active_group == "A" else "A"
		_refresh_objects()
		visual_effects.trigger_jump()
		visual_effects.trigger_toggle()
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_R:
		request_level_load(current_level)
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_ESCAPE:
		get_tree().paused = not get_tree().paused

func _physics_process(delta: float) -> void:
	if get_tree().paused:
		return
	if not gameplay_started:
		return
	if dying:
		death_timer -= delta
		queue_redraw()
		if death_timer <= 0.0:
			request_level_load(current_level)
		return
	time_left -= delta
	# Keep the HUD focused on the hidden-countdown feedback. World, level,
	# and toggle-group labels are intentionally not shown during play.
	hud.text = "%.1f" % maxf(time_left, 0.0)
	if time_left <= 0.0:
		begin_death("timeout")
		return
	if player and (player.position.x < 0 or player.position.y < 0 or player.position.x > current_scene.level_size.x or player.position.y > current_scene.level_size.y):
		begin_death("void")
		return
	# Signal delivery can be missed while a scene is being swapped, so use a
	# small, fair direct overlap check as a second reliable spike path.
	if player:
		var player_rect := Rect2(player.global_position - Vector2(12, 12), Vector2(24, 24))
		for spike in get_tree().get_nodes_in_group("spikes"):
			var spike_rect := Rect2(spike.global_position - Vector2(18, 12), Vector2(36, 24))
			if spike.is_dangerous(active_group) and player_rect.intersects(spike_rect):
				begin_death("spikes")
				return
		for head_bop in get_tree().get_nodes_in_group("head_bops"):
			var head_rect := Rect2(head_bop.global_position - Vector2(18, 12), Vector2(36, 24))
			if player_rect.intersects(head_rect):
				begin_death("head_smash")
				return

func _refresh_objects() -> void:
	for block in get_tree().get_nodes_in_group("toggle_blocks"):
		block.set_active_group(active_group)
	for spike in get_tree().get_nodes_in_group("spikes"):
		spike.set_active_group(active_group)

func on_spike_hit(spike: IdiotSpike) -> void:
	if spike.is_dangerous(active_group):
		begin_death("spikes")

func on_head_bop_hit(_head_bop: IdiotHeadBop) -> void:
	begin_death("head_smash")

func begin_death(reason: String) -> void:
	if dying or reset_in_progress or not is_instance_valid(player):
		return
	dying = true
	death_reason = reason
	death_timer = death_respawn_delay
	death_position = player.global_position
	player.set_physics_process(false)
	player.visible = false
	music_player.stop()
	_clear_death_effects()
	visual_effects.trigger_death()
	active_death_effect = DEATH_EFFECT_SCENE.instantiate()
	active_death_effect.position = death_position
	effects_root.add_child(active_death_effect)

func _clear_death_effects() -> void:
	if is_instance_valid(active_death_effect):
		active_death_effect.queue_free()
		active_death_effect = null
	for effect in get_tree().get_nodes_in_group("death_effects"):
		if is_instance_valid(effect):
			effect.queue_free()

func _on_level_finished() -> void:
	# Area2D can emit body_entered/body_exited repeatedly while the player is
	# standing in the finish. Only one transition may be accepted.
	if level_transition_in_progress or level_set_complete or reset_in_progress or dying:
		return
	level_transition_in_progress = true
	if is_instance_valid(player):
		player.set_physics_process(false)
	var next_level := Vector2i(current_level.x, current_level.y + 1)
	if LEVELS.has(next_level):
		request_level_load(next_level)
	else:
		level_set_complete = true
		if is_instance_valid(player):
			player.velocity = Vector2.ZERO
		hud.text = "COMPLETE — R TO REPLAY"
	level_transition_in_progress = false
