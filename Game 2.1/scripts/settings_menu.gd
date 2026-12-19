extends Control
## Small runtime settings overlay for master volume and fullscreen mode.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0.01, 0.02, 0.04, 0.82)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := _make_panel()
	var title := Label.new()
	title.text = "SETTINGS"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("f4d178"))
	panel.add_child(title)

	var volume_label := Label.new()
	volume_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	volume_label.add_theme_font_size_override("font_size", 19)
	volume_label.add_theme_color_override("font_color", Color("dce7e8"))
	volume_label.text = "MASTER VOLUME  %d%%" % roundi(AudioManager.master_volume * 100.0)
	panel.add_child(volume_label)

	var volume_slider := HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 100.0
	volume_slider.step = 1.0
	volume_slider.value = AudioManager.master_volume * 100.0
	volume_slider.custom_minimum_size = Vector2(360.0, 32.0)
	volume_slider.value_changed.connect(_on_volume_changed.bind(volume_label))
	panel.add_child(volume_slider)

	var fullscreen_toggle := CheckButton.new()
	fullscreen_toggle.text = "FULLSCREEN"
	fullscreen_toggle.alignment = HORIZONTAL_ALIGNMENT_CENTER
	fullscreen_toggle.button_pressed = AudioManager.fullscreen_enabled
	fullscreen_toggle.toggled.connect(AudioManager.set_fullscreen)
	panel.add_child(fullscreen_toggle)
	panel.add_child(_make_button("CLOSE", _close))
	panel.get_child(4).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_close()
		get_viewport().set_input_as_handled()


func _make_panel() -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.5
	panel.anchor_bottom = 0.5
	panel.offset_left = -250.0
	panel.offset_right = 250.0
	panel.offset_top = -180.0
	panel.offset_bottom = 180.0
	var style := StyleBoxFlat.new()
	style.bg_color = Color("263746")
	style.border_color = Color("73847d")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 34.0
	style.content_margin_right = 34.0
	style.content_margin_top = 28.0
	style.content_margin_bottom = 28.0
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	panel.add_child(box)
	return box


func _make_button(label: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = label
	button.custom_minimum_size = Vector2(360.0, 48.0)
	button.add_theme_font_size_override("font_size", 20)
	button.pressed.connect(callback)
	return button


func _on_volume_changed(value: float, volume_label: Label) -> void:
	AudioManager.set_master_volume(value / 100.0)
	volume_label.text = "MASTER VOLUME  %d%%" % roundi(value)


func _close() -> void:
	queue_free()
