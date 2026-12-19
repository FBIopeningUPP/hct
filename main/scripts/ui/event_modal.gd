extends PanelContainer

@onready var title_label: Label = $MarginContainer/VBoxContainer/Header/TitleLabel
@onready var btn_close: Button = $MarginContainer/VBoxContianer/Header/BtnClose
@onready var content_box: VBoxContainer = $MarginContainer/VBoxContainer/ContentBox

var _event_name: String = "Meetup"
var _clout_reward: int = 40
var _checked_in: int = 0

func _ready() -> void:
	GameState.push_decision_lock()
	btn_close.visible = false
	_beat_1_checkin()

func setup(event_name: String, clout_reward: int) -> void:
	_event_name = event_name
	_clout_reward = clout_reward
	
func _clear_content() -> void:
	for child in content_box.get_children():
		child.queue_free()

func _beat_1_checkin() -> void:
	_clear_content()
	title_label.text = "1/4 Check-In: " + _event_name
	_checked_in = 0
	
	var lbl := Label.new()
	lbl.text = "Click all 5 arriving teens to check them in!"
	content_box.add_child(lbl)
	
	var grid := GridContainer.new()
	grid.columns = 3
	content_box.add_child(grid)
	
	for i in 5:
		var btn := Button.new()
		btn.text = "Teen #%d" % (i + 1)
		btn.pressed.connect(func():
			btn.disabled = true
			btn.text = "Checked IN"
			_checked_in += 1
			SfxManager.play_click()
			if _checked_in >= 5:
				_beat_2_snacks()
		)
		grid.add_child(btn)

func _beat_2_snacks() -> void:
	_clear_content()
	title_label.text = "2/4 Snacks"
	
	var lbl := Label.new()
	lbl.text = "Teens are hungry. whats the snack plan"
	content_box.add_child(lbl)
	
	var btn_good := Button.new()
	btn_good.text = "Order Pizza & Boba (-$100, +5 Vibe)"
	btn_good.disabled = GameState.cash < 100
	btn_good.pressed.connect(func():
		GameState.cash -= 100
		GameState.community += 5
		_beat_3_incident()
	)
	content_box.add_child(btn_good)
	
	var btn_skimp := Button.new()
	btn_skimp.text = "Tap Water Only ($0, -5 Vibe Hangry Event)"
	btn_skimp.pressed.connect(func():
		GameState.community -= 5
		_beat_3_incident()
	)
	content_box.add_child(btn_skimp)

func _beat_3_incident() -> void:
	_clear_content()
	title_label.text = "3/4 Incident!"
	
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.text = "Wi-Fi just dropped right before demos!"
	content_box.add_child(lbl)
	
	var btn_fix := Button.new()
	btn_fix.test = "Hotspot + Reboot router"
	btn_fix.pressed.connect(func():
		SfxManager.play_click()
		_beat_4_demos()
	)
	content_box.add_child(btn_fix)
	
func _beat_4_demos() -> void:
	_clear_content()
	title_label.text = "4/4 Demo spotlight & Closing photo"
	
	var lbl := Label.new()
	lbl.text = "Pick a project to spotlight on stage:"
	content_box.add_child(lbl)
	
	for proj in ["AI Toaster", "3D printer Keycap"]:
		var btn := Button.new()
		btn.text = "Spotlight: " + proj
		btn.pressed.connect(func():
			GameState.clout += _clout_reward
			InboxManager.capture_scrapbook("Hosted %s!" % _event_name)
			SfxManager.play_cash()
			GameState.pop_decision_lock()
			queue_free()
		)
		content_box.add_child(btn)
