extends Control
class_name IdiotMainMenu

const SETTINGS_PATH := "user://you_ar_an_idoit_settings.cfg"
const FONT_PATH := "res://addons/phantom_camera/fonts/Nunito-Black.ttf"

var game: Node
var title: Label
var menu_column: VBoxContainer
var settings_panel: VBoxContainer
var status_label: Label
var video: IdiotMenuVideo
var settings := {
	"master_volume": 0.8,
	"music_volume": 0.8,
	"corruption_intensity": 0.75,
	"glitch_frequency": 0.8,
	"animation_intensity": 1.0,
	"film_grain": 0.55,
	"scanlines": 0.45,
	"fullscreen": false,
}
var rng := RandomNumberGenerator.new()
var glitch_timer := 2.0
var glitch_duration := 0.0
var glitch_offset := 0.0

func _ready() -> void:
	game = get_parent().get_parent()
	rng.seed = 81231
	_load_settings()
	_build_interface()
	_apply_audio_settings()

func _process(delta: float) -> void:
	if settings_panel != null and settings_panel.visible:
		return
	glitch_timer -= delta * float(settings["glitch_frequency"])
	if glitch_timer <= 0.0:
		glitch_timer = rng.randf_range(2.5, 7.0)
		glitch_duration = rng.randf_range(0.08, 0.24)
		glitch_offset = rng.randf_range(-8.0, 8.0) * float(settings["corruption_intensity"])
	if glitch_duration > 0.0:
		glitch_duration -= delta
		_apply_ui_glitch()
	else:
		_apply_ui_glitch(0.0)

func _build_interface() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_PASS
	var black := ColorRect.new()
	black.color = Color(0.01, 0.01, 0.01, 1.0)
	black.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(black)

	video = IdiotMenuVideo.new()
	video.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	video.offset_left = -720.0
	video.offset_top = 0.0
	video.offset_right = 0.0
	video.offset_bottom = 650.0
	video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(video)
	for quote_data in [
		["WE HEARD IT MOVE.", Vector2(520, 170)],
		["DO NOT REASSEMBLE THE SIGNAL.", Vector2(700, 430)],
		["FRAME 000 / SUBJECT MISSING", Vector2(790, 95)]
	]:
		var quote := Label.new()
		quote.text = quote_data[0]
		quote.position = quote_data[1]
		quote.add_theme_font_override("font", load(FONT_PATH))
		quote.add_theme_font_size_override("font_size", 11)
		quote.add_theme_color_override("font_color", Color(0.78, 0.78, 0.78, 0.72))
		quote.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(quote)

	var left := VBoxContainer.new()
	left.set_anchors_preset(Control.PRESET_TOP_LEFT)
	left.position = Vector2(55, 78)
	left.size = Vector2(360, 500)
	left.add_theme_constant_override("separation", 16)
	add_child(left)

	title = Label.new()
	title.text = "YOU AR AN IDOIT"
	title.add_theme_font_override("font", load(FONT_PATH))
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92, 1.0))
	title.custom_minimum_size = Vector2(0, 86)
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	left.add_child(title)

	var rule := HSeparator.new()
	rule.modulate = Color(0.55, 0.55, 0.55, 0.6)
	left.add_child(rule)

	menu_column = VBoxContainer.new()
	menu_column.add_theme_constant_override("separation", 8)
	left.add_child(menu_column)
	_add_menu_button("PLAY", _on_play_pressed)
	_add_menu_button("SETTINGS", _on_settings_pressed)
	_add_menu_button("QUIT", _on_quit_pressed)

	status_label = Label.new()
	status_label.text = "SIGNAL // WAITING"
	status_label.add_theme_font_override("font", load(FONT_PATH))
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.add_theme_color_override("font_color", Color(0.55, 0.55, 0.55, 1.0))
	left.add_child(status_label)
	var metadata := Label.new()
	metadata.text = "ARCHIVE 07-19 // RECOVERED\nNO CARRIER / FRAME LOSS 43%\nID: YAAI-NULL-0007"
	metadata.add_theme_font_override("font", load(FONT_PATH))
	metadata.add_theme_font_size_override("font_size", 10)
	metadata.add_theme_color_override("font_color", Color(0.38, 0.38, 0.38, 1.0))
	metadata.position = Vector2(8, 442)
	left.add_child(metadata)

	_build_settings(left)

func _add_menu_button(label_text: String, callback: Callable) -> void:
	var button := Button.new()
	button.text = label_text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.custom_minimum_size = Vector2(250, 48)
	button.add_theme_font_override("font", load(FONT_PATH))
	button.add_theme_font_size_override("font_size", 22)
	button.add_theme_color_override("font_color", Color(0.72, 0.72, 0.72, 1.0))
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)
	button.add_theme_stylebox_override("normal", _flat_style(Color(0, 0, 0, 0)))
	button.add_theme_stylebox_override("hover", _flat_style(Color(0.35, 0.35, 0.35, 0.14)))
	button.add_theme_stylebox_override("pressed", _flat_style(Color(0.7, 0.7, 0.7, 0.16)))
	button.pressed.connect(callback)
	button.mouse_entered.connect(func(): _hover_button(button, true))
	button.mouse_exited.connect(func(): _hover_button(button, false))
	menu_column.add_child(button)

func _flat_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_width_bottom = 1
	style.border_color = Color(0.35, 0.35, 0.35, 0.35)
	style.content_margin_left = 8
	return style

func _hover_button(button: Button, hovering: bool) -> void:
	var target := 12.0 if hovering else 0.0
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(button, "position:x", target, 0.16)
	if hovering:
		status_label.text = "SIGNAL // INPUT " + button.text

func _build_settings(left: VBoxContainer) -> void:
	settings_panel = VBoxContainer.new()
	settings_panel.visible = false
	settings_panel.add_theme_constant_override("separation", 8)
	left.add_child(settings_panel)
	var heading := Label.new()
	heading.text = "SETTINGS"
	heading.add_theme_font_override("font", load(FONT_PATH))
	heading.add_theme_font_size_override("font_size", 25)
	settings_panel.add_child(heading)
	_add_slider("MASTER VOLUME", "master_volume")
	_add_slider("MUSIC VOLUME", "music_volume")
	_add_slider("CORRUPTION", "corruption_intensity")
	_add_slider("GLITCH FREQUENCY", "glitch_frequency")
	_add_slider("ANIMATION", "animation_intensity")
	_add_slider("FILM GRAIN", "film_grain")
	_add_slider("SCANLINES", "scanlines")
	var fullscreen := CheckButton.new()
	fullscreen.text = "FULLSCREEN"
	fullscreen.button_pressed = bool(settings["fullscreen"])
	fullscreen.toggled.connect(func(value):
		settings["fullscreen"] = value
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if value else DisplayServer.WINDOW_MODE_WINDOWED)
		_save_settings()
	)
	settings_panel.add_child(fullscreen)
	var back := Button.new()
	back.text = "RETURN"
	back.add_theme_font_override("font", load(FONT_PATH))
	back.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75, 1.0))
	back.add_theme_stylebox_override("normal", _flat_style(Color(0, 0, 0, 0)))
	back.pressed.connect(_on_settings_back)
	settings_panel.add_child(back)

func _add_slider(label_text: String, key: String) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	var label := Label.new()
	label.text = label_text
	label.add_theme_font_override("font", load(FONT_PATH))
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6, 1.0))
	row.add_child(label)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.5
	slider.step = 0.01
	slider.value = float(settings[key])
	slider.custom_minimum_size = Vector2(250, 24)
	slider.value_changed.connect(func(value):
		settings[key] = value
		if key == "film_grain" and video != null:
			video.grain_intensity = value
		if key == "scanlines" and video != null:
			video.scanline_intensity = value
		if key == "corruption_intensity" and video != null:
			video.corruption_intensity = value
		_apply_audio_settings()
		_save_settings()
	)
	row.add_child(slider)
	settings_panel.add_child(row)

func _on_play_pressed() -> void:
	status_label.text = "SIGNAL // CONNECTING"
	if game != null and game.has_method("begin_menu_transition"):
		game.begin_menu_transition()

func _on_settings_pressed() -> void:
	menu_column.visible = false
	settings_panel.visible = true
	status_label.text = "SIGNAL // CONFIGURATION"

func _on_settings_back() -> void:
	settings_panel.visible = false
	menu_column.visible = true
	status_label.text = "SIGNAL // WAITING"

func _on_quit_pressed() -> void:
	get_tree().quit()

func _apply_ui_glitch(amount: float = 1.0) -> void:
	if title == null:
		return
	var displacement := glitch_offset * amount
	title.position.x = displacement
	if video != null:
		video.position.x = -650.0 + displacement * 0.35

func _apply_audio_settings() -> void:
	if game == null or not is_instance_valid(game):
		return
	var music := game.get_node_or_null("Music") as AudioStreamPlayer
	if music != null:
		var volume := clampf(float(settings["master_volume"]) * float(settings["music_volume"]), 0.001, 1.0)
		music.volume_db = linear_to_db(volume)

func _save_settings() -> void:
	var config := ConfigFile.new()
	for key in settings:
		config.set_value("settings", key, settings[key])
	config.save(SETTINGS_PATH)

func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return
	for key in settings:
		if config.has_section_key("settings", key):
			settings[key] = config.get_value("settings", key, settings[key])
