extends PanelContainer
const EVENT_MODAL = preload("res://scenes/ui/event_modal.tscn")
@onready var title_label: Label = $MarginContainer/VBoxContainer/Header/TitleLabel
@onready var btn_close: Button = $MarginContainer/VBoxContainer/Header/BtnClose
@onready var content_box: VBoxContainer = $MarginContainer/VBoxContainer/ContentBox

var _mode: String = "inbox"

func _ready() -> void:
	GameState.push_decision_lock()
	btn_close.pressed.connect(_close)
	_refresh()

func open_mode(mode: String) -> void:
	_mode = mode
	if is_node_ready():
		_refresh()

func _clear_content() -> void:
	for child in content_box.get_children():
		child.queue_free()

func _refresh() -> void:
	_clear_content()
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_box.add_child(scroll)
	
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)
	
	if _mode == "inbox":
		title_label.text = "Inbox"
		for msg in InboxManager.messages:
			msg["read"] = true
			var lbl := Label.new()
			lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lbl.text = "[%s]\n%s" % [msg["title"], msg["body"]]
			list.add_child(lbl)
			
			if msg["reward_cash"] > 0 and not msg["claimed"]:
				var pitch_row := HBoxContainer.new()
				pitch_row.add_theme_constant_override("sepration", 0)
				var pithces := [
					["Honest ($%d)" % msg["reward_cash"], 1, -3],
					["Convincing ($%d)" % int(msg["reward_cash"] * 1.25), 1.25, -5],
					["Degen ($%d)" % int(msg["reward_cash"] * 1.5), 1.6, -10],
				]
				for p in pitches:
					var btn := Button.new()
					btn.text = p[0]
					btn.pressed.connect(func():
						msg["claimed"] = true
						GameState.add_cash(int(msg["reward_cash"] * p[1]))
						GameState.community += p[2]
						SfxManager.play_cash()
						_refresh()
					)
					pitch_row.add_child(btn)
			list.add_child(HSeparator.new())
	
	elif _mode == "scrapbook":
		title_label.text = "Scrapbook (%d)" % InboxManager.scrapbook_photos.size()
		if InboxManager.scrapbook_photos.is_empty():
			var empty := Label.new()
			empty.text = "no photos yet level up or ship a ysws to snap a memory"
			list.add_child(empty)
			return
		for photo in InboxManager.scrapbook_photos:
			var cap := Label.new()
			cap.text = photo["caption"]
			list.add_child(cap)
			var tex_rect := TextureRect.new()
			tex_rect.custom_minimum_size = Vector2(240, 135)
			tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tex_rect.texture = photo["tex"]
			list.add_child(tex_rect)
	
	elif _mode == "events":
		title_label.text = "Offline Events"
		var tiers := [
			["Satellite: Boba Bash(local)", 400, 19],
			["Satellite: Daydream (global)", 800, 32],
			["Haven (Game Dev)", 1200, 45],
			["Meetup (20-40 kids)", 1000, 40],
			["Hackathon (60-150 kids)", 15000, 120],
			["Camp (3 days)", 45000, 200],
			["International (200+ kids, flights)", 120000, 400],
		]
		for t in tiers:
			var row := HBoxContainer.new()
			var lbl := Label.new()
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.text = "%s - $%d (+%d Clout)" % [t[0], t[1], t[2]]
			row.add_child(lbl)
			
			var btn := Button.new()
			btn.text = "Host"
			btn.disabled = GameState.cash < t[1]
			btn.pressed.connect(func():
				GameState.cash -= t[1]
				btn.pressed.connect(func():
					GameState.cash -= t[1]
					var em := EVENT_MODAL.instantiate()
					get_parent().add_child(em)
					em.setup(t[0], t[2])
					_close()
				)
				_refresh()
			)
			row.add_child(btn)
			list.add_child(row)

func _close() -> void:
	GameState.pop_decision_lock()
	queue_free()
