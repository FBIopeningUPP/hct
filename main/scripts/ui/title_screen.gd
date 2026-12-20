extends Control

@onready var btn_continue: Button = $CenterContainer/VBoxContainer/BtnContinue
@onready var btn_new_run: Button = $CenterContainer/VBoxContainer/BtnNewRun
@onready var btn_credits: Button = $CenterContainer/VBoxContainer/BtnCredits

const CREDIT_TEXT := """HACK CLUB TYCOON

A pixel-art tycoon about running a teen nonprofit from one laptop.

ART
Modern Interiors (free version) - LimeZu
Tiny Home Office - Junnolu
Villagers & Portraits - Villagers pack
Office Furniture Pixel Art

UI & FONTS
Generic Dark Pixel GUI + Nb Pixel Font Bundle
BoldPixels by YukiPixels (CC BY-SA 4.0)

ENGINE & TOOLS
Godot 4
godot_super-wakatime addon

Sound effects are synthesised at runtime - no third-party audio.

Full licence details in credits.md, including the
non-commercial terms of the Modern Interiors free pack."""

func _ready() -> void:
	btn_continue.disabled = not SaveManager.has_save()
	btn_continue.pressed.connect(_on_continue)
	btn_new_run.pressed.connect(_on_new_run)
	btn_credits.pressed.connect(_on_credits)

func _on_continue() -> void:
	if SaveManager.load_game():
		get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_new_run() -> void:
	SaveManager.new_game()
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		var overlay := get_node_or_null("CreditsOverlay")
		if overlay:
			overlay.queue_free()
			get_viewport().set_input_as_handled()

func _on_credits() -> void:
	if has_node("CreditsOverlay"):
		return
	var overlay := Control.new()
	overlay.name = "CreditsOverlay"
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var dim := ColorRect.new()
	overlay.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.04, 0.05, 0.07, 0.94)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.pressed:
			overlay.queue_free()
	)

	var panel := PanelContainer.new()
	overlay.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 260.0
	panel.offset_top = 90.0
	panel.offset_right = -260.0
	panel.offset_bottom = -90.0

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.105882, 0.113725, 0.137255, 0.99)
	sb.border_color = Color(0.27451, 0.298039, 0.368627, 1)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(3)
	panel.add_theme_stylebox_override("panel", sb)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 16)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	margin.add_child(vbox)

	var head := HBoxContainer.new()
	vbox.add_child(head)

	var title := Label.new()
	title.text = "Credits"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 14)
	title.add_theme_color_override("font_color", Color(1, 0.85, 0.45))
	head.add_child(title)

	var btn_close := Button.new()
	btn_close.text = "Back"
	btn_close.custom_minimum_size = Vector2(60, 24)
	btn_close.pressed.connect(func(): overlay.queue_free())
	head.add_child(btn_close)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	var body := Label.new()
	body.text = CREDIT_TEXT
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_color_override("font_color", Color(0.86, 0.88, 0.93))
	scroll.add_child(body)
