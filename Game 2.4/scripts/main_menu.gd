extends Control
## Start screen shown before entering the level.

const SETTINGS_SCENE: PackedScene = preload("res://ui/settings_menu.tscn")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	AudioManager.play_music("menu")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("172636")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var skyline := ColorRect.new()
	skyline.color = Color("263d54")
	skyline.position = Vector2(0.0, 460.0)
	skyline.size = Vector2(1280.0, 260.0)
	add_child(skyline)
	for index in range(12):
		var building := ColorRect.new()
		building.color = Color("1e3044")
		building.position = Vector2(float(index) * 116.0, 395.0 + float((index * 43) % 75))
		building.size = Vector2(84.0, 325.0)
		add_child(building)

	var title := Label.new()
	title.text = "RUN  /  GUN"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(0.0, 100.0)
	title.size = Vector2(1280.0, 76.0)
	title.add_theme_font_size_override("font_size", 58)
	title.add_theme_color_override("font_color", Color("f4d178"))
	add_child(title)

	var subtitle := Label.new()
	subtitle.text = "ONE SOLDIER. A VERY BAD DAY FOR THE ENEMY."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.position = Vector2(0.0, 184.0)
	subtitle.size = Vector2(1280.0, 30.0)
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color("c1d0d5"))
	add_child(subtitle)

	var panel := _make_panel()
	panel.offset_top = -158.0
	panel.offset_bottom = 158.0
	var high_score := Label.new()
	high_score.text = "HIGH SCORE  %06d" % SaveData.load_high_score()
	high_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	high_score.add_theme_font_size_override("font_size", 22)
	high_score.add_theme_color_override("font_color", Color("f0d27c"))
	panel.add_child(high_score)
	var start_button := _make_button("START GAME", _start_game)
	panel.add_child(start_button)
	panel.add_child(_make_button("SETTINGS", _open_settings))
	panel.add_child(_make_button("QUIT", _quit_game))
	start_button.grab_focus()

	var controls := Label.new()
	controls.text = "MOVE A/D   JUMP SPACE   SHOOT J   GRENADE G   INTERACT E"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.position = Vector2(0.0, 650.0)
	controls.size = Vector2(1280.0, 32.0)
	controls.add_theme_font_size_override("font_size", 17)
	controls.add_theme_color_override("font_color", Color("c1d0d5"))
	add_child(controls)


func _make_panel() -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -210.0
	panel.offset_right = 210.0
	panel.offset_top = -112.0
	panel.offset_bottom = 112.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color("263746")
	style.border_color = Color("677b7c")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 28.0
	style.content_margin_right = 28.0
	style.content_margin_top = 24.0
	style.content_margin_bottom = 24.0
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)
	return box


func _make_button(label: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(330.0, 48.0)
	button.add_theme_font_size_override("font_size", 21)
	button.pressed.connect(callback)
	return button


func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _open_settings() -> void:
	add_child(SETTINGS_SCENE.instantiate())


func _quit_game() -> void:
	get_tree().quit()
