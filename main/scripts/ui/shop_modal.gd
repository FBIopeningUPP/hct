extends PanelContainer

@onready var title_label: Label = $MarginContainer/VBoxContainer/Header/TitleLabel
@onready var btn_close: Button = $MarginContainer/VBoxContainer/Header/BtnClose
@onready var content_box: VBoxContainer = $MarginContainer/VBoxContainer/ContentBox

func _ready() -> void:
	GameState.push_decision_lock()
	btn_close.pressed.connect(_close)
	ShopManager.furniture_bought.connect(func(_item): _refresh())
	ShopManager.room_upgraded.connect(func(_t, _n): _refresh())
	_refresh()

func _clear_content() -> void:
	for child in content_box.get_children():
		child.queue_free()

func _refresh() -> void:
	_clear_content()
	title_label.text = "Office Shop"
	
	var cur_tier := ContractManager.room_tier
	var cur_info: Dictionary = ShopManager.ROOM_TIERS[cur_tier]
	var room_row := HBoxContainer.new()
	room_row.add_theme_constant_override("separation", 8)
	
	var room_lbl := Label.new()
	room_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if cur_tier + 1 < ShopManager.ROOM_TIERS.size():
		var nxt: Dictionary = ShopManager.ROOM_TIERS[cur_tier + 1]
		room_lbl.text = "Room: %s (%d desks)\nNext: %s - $%d - %d Clout" % [
			cur_info["name"], cur_info["desks"], nxt["name"], nxt["cost"], nxt["clout"]
		]
	else:
		room_lbl.text = "Room: %s (MAX TIERS!)" % cur_info["name"]
	room_row.add_child(room_lbl)
	
	if cur_tier + 1 < ShopManager.ROOM_TIERS.size():
		var btn_up := Button.new()
		btn_up.text = "Upgrade"
		btn_up.disabled = not ShopManager.can_upgrade_room()
		btn_up.pressed.connect(func(): ShopManager.upgrade_room())
		room_row.add_child(btn_up)
	content_box.add_child(room_row)
	
	content_box.add_child(HSeparator.new())
	
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_box.add_child(scroll)
	
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	
	for item in ShopManager.CATALOG:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		
		var icon := TextureRect.new()
		icon.custom_minimum_size = Vector2(32, 32)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists(item["tex"]):
			icon.texture = load(item["tex"])
		row.add_child(icon)
		
		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.text = "%s [%s] - $%d\n%s" % [item["name"], item["category"], item["cost"], item["desc"]]
		row.add_child(info)
		
		var btn_buy := Button.new()
		btn_buy.text = "Buy $%d" % item["cost"]
		btn_buy.disabled = GameState.cash < item["cost"]
		btn_buy.pressed.connect(func(): ShopManager.buy_furniture(item))
		row.add_child(btn_buy)
		
		list.add_child(row)
	
func _close() -> void:
	GameState.pop_decision_lock()
	queue_free()
