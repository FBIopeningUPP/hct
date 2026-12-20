extends PanelContainer

@onready var title_label: Label = $MarginContainer/VBoxContainer/Header/TitleLabel
@onready var btn_close: Button = $MarginContainer/VBoxContainer/Header/BtnClose
@onready var content_box: VBoxContainer = $MarginContainer/VBoxContainer/ContentBox


func _ready() -> void:
	GameState.push_decision_lock()
	btn_close.visible = false
	_build_ending()


func _build_ending() -> void:
	var ending_title := "ENDING: The Quiet Kid"
	var ending_body := "Small, stable, honest. You shipped good stuff and kept it real."

	if ContractManager.missed_rent_streak >= 3:
		ending_title = "ENDING: The Flameout"
		ending_body = "Evicted! Everything cancelled, but your Scrapbook is full of memories."
	elif GameState.clout >= 1000:
		if GameState.community >= 60:
			ending_title = "ENDING: HCT Classic"
			ending_body = "High clout, high community! You built the weird teen org you wanted."
		elif GameState.cash >= 100000:
			ending_title = "ENDING: The Corp"
			ending_body = "High cash, low vibe. Sponsor banners everywhere, gappies type in silence."

	title_label.text = ending_title

	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.text = "%s\n\n--- SCORE CARD ---\nWeeks: %d | Total Earned: $%d\nPeak Clout: %d | Team: %d | Scrapbook Photos: %d" % [
		ending_body, GameState.week, GameState.total_earned, GameState.clout,
		1 + RosterManager.team.size(), InboxManager.scrapbook_photos.size()
	]
	content_box.add_child(lbl)

	var btn_keep := Button.new()
	btn_keep.text = "Keep Playing"
	btn_keep.pressed.connect(func():
		GameState.pop_decision_lock()
		queue_free()
	)
	content_box.add_child(btn_keep)

	var btn_ng := Button.new()
	btn_ng.text = "New Game+ (Reset Run)"
	btn_ng.pressed.connect(func():
		GameState.pop_decision_lock()
		SaveManager.new_game()
		get_tree().reload_current_scene()
	)
	content_box.add_child(btn_ng)
	SaveManager.save_game()
