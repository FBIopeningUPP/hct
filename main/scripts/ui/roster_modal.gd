extends PanelContainer

@onready var title_label: Label = $MarginContainer/VBoxContainer/Header/TitleLabel
@onready var btn_close: Button = $MarginContainer/VBoxContainer/Header/BtnClose
@onready var content_box: VBoxContainer = $MarginContainer/VBoxContainer/ContentBox

var _showing_hire: bool = false

func _ready() -> void:
	GameState.push_decision_lock()
	btn_close.pressed.connect(_close)
	RosterManager.roster_changed.connect(_refresh)
	_refresh()

func open_tab(hire_tab: bool) -> void:
	_showing_hire = hire_tab
	if is_node_ready():
		_refresh()

func _clear_content() -> void:
	for child in content_box.get_children():
		child.queue_free()

func _refresh() -> void:
	_clear_content()
	title_label.text = "Hire Contributors ($150)" if _showing_hire else "Your Team"
	
	var tab_row := HBoxContainer.new()
	tab_row.add_theme_constant_override("separation", 8)
	var btn_team := Button.new()
	btn_team.text = "Team (%d)" % (1 + RosterManager.team.size())
	btn_team.pressed.connect(func():
		_showing_hire = false
		_refresh()
	)
	tab_row.add_child(btn_team)
	
	var btn_hire := Button.new()
	btn_hire.text = "Hire Pool(%d)" % RosterManager.hire_pool.size()
	btn_hire.pressed.connect(func():
		_showing_hire = true
		_refresh()
	)
	tab_row.add_child(btn_hire)
	content_box.add_child(tab_row)
	
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_box.add_child(scroll)
	
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	
	if _showing_hire:
		if RosterManager.hire_pool.is_empty():
			var empty := Label.new()
			empty.text = "No applicants left this week. Check back Monday!"
			list.add_child(empty)
			return
		for g in RosterManager.hire_pool:
			list.add_child(_make_gappy_row(g, true))
	else:
		var founder_lbl := Label.new()
		founder_lbl.text = "Banana (You) - Founder & Executive Director"
		list.add_child(founder_lbl)
		for g in RosterManager.team:
			list.add_child(_make_gappy_row(g, false))

func _make_gappy_row(g: GappyData, is_hire: bool) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	
	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(48, 48)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var expr := "neutral"
	match g.get_mood():
		GappyData.Mood.HAPPY: expr = "happy"
		GappyData.Mood.TIRED: expr = "sad"
		GappyData.Mood.BURNT_OUT: expr = "angry"
	var path := "res://assets/characters/villagers/portraits/%s/single/%s_%s.png" % [g.sprite_id, g.sprite_id, expr]
	if ResourceLoader.exists(path):
		portrait.texture = load(path)
	row.add_child(portrait)
	
	var info := Label.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.text = "%s (%s ~ %s)\nB:%d D:%d T:%d C:%d | %s | E:%d/%d" % [g.gappy_name, g.get_title(), g.post_title, g.build, g.design, g.talk, g.care, g.quirk, g.energy, g.max_energy]
	row.add_child(info)
	
	if is_hire:
		var btn := Button.new()
		btn.text = "Hire $150"
		btn.disabled = GameState.cash < RosterManager.DESK_SETUP_COST
		btn.pressed.connect(func(): RosterManager.hire_gappy(g))
		row.add_child(btn)
	else:
		var name_edit := LineEdit.new()
		name_edit.custom_minimum_size = Vector2(85, 28)
		name_edit.placeholder_text = "Rename..."
		name_edit.text_submitted.connect(func(new_txt: String):
			RosterManager.rename_gappy(g, new_txt)
		)
		row.add_child(name_edit)
		
		var div_opt := OptionButton.new()
		for d_name in ["HQ", "YSWS", "HCB", "FRAUD SQUAD", "CREWS"]:
			div_opt.add_item(d_name)
		div_opt.selected = g.division
		div_opt.item_selected.connect(func(idx: int):
			g.division = idx
			RosterManager.roster_changed.emit()
		)
		row.add_child(div_opt)
		
		if g.level < 4:
			var btn_promo := Button.new()
			btn_promo.text = "Promote (10 Clout)"
			btn_promo.disabled = GameState.clout < 10
			btn_promo.pressed.connect(func():
				GameState.clout -= 10
				g.level += 1
				if g.level >= 3:
					g.layer = GappyData.Layer.STAFF
				RosterManager.roster_changed.emit()
			)
			row.add_child(btn_promo)
		
		if not g.is_founder_friend:
			var btn_fire := Button.new()
			btn_fire.text = "Fire"
			btn_fire.pressed.connect(func(): RosterManager.fire_gappy(g))
			row.add_child(btn_fire)
	return row
	
func _close() -> void:
	GameState.pop_decision_lock()
	queue_free()
