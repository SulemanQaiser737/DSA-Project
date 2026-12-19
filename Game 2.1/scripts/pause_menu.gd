extends Control
## In-game pause panel. This node continues processing while the level is paused.

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.015, 0.025, 0.045, 0.78)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := _make_panel()
	var title := Label.new()
	title.text = "PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color("f4d178"))
	panel.add_child(title)
	panel.add_child(_make_button("RESUME", _resume))
	panel.add_child(_make_button("SETTINGS", _open_settings))
	panel.add_child(_make_button("RESTART LEVEL", _restart))
	panel.add_child(_make_button("MAIN MENU", _main_menu))
	panel.add_child(_make_button("QUIT", _quit_game))
	panel.get_child(1).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_resume()
		get_viewport().set_input_as_handled()


func _make_panel() -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -230.0
	panel.offset_right = 230.0
	panel.offset_top = -230.0
	panel.offset_bottom = 230.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color("273847")
	style.border_color = Color("7b8981")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 30.0
	style.content_margin_right = 30.0
	style.content_margin_top = 30.0
	style.content_margin_bottom = 30.0
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	return box


func _make_button(label: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(360.0, 48.0)
	button.add_theme_font_size_override("font_size", 20)
	button.pressed.connect(callback)
	return button


func _resume() -> void:
	get_tree().paused = false
	queue_free()


func _open_settings() -> void:
	add_child(SETTINGS_SCENE.instantiate())


func _restart() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _main_menu() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://ui/main_menu.tscn")


func _quit_game() -> void:
	get_tree().quit()
