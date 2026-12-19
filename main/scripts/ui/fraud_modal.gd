extends PanelContainer

@onready var title_label: Label = $MarginContainer/VBoxContainer/Header/TitleLabel
@onready var btn_close: Button = $MarginContainer/VBoxContainer/Header/BtnClose
@onready var content_box: VBoxContainer = $MarginContainer/VBoxContainer/ContentBox

var _tab: int = 0 # 0: Queue, 1: Appeals, 2: Rules
var _audits_done: int = 0


func _ready() -> void:
	GameState.push_decision_lock()
	btn_close.pressed.connect(_close)
	_refresh()


func _clear_content() -> void:
	for child in content_box.get_children():
		child.queue_free()


func _refresh() -> void:
	_clear_content()
	title_label.text = "Fraud Squad (Audit Queue: %d)" % YswsManager.fraud_queue.size()

	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	for i in ["Audit Queue", "Appeals", "Rules"]:
		var idx := ["Audit Queue", "Appeals", "Rules"].find(i)
		var b := Button.new()
		b.text = i
		b.pressed.connect(func():
			_tab = idx
			_refresh()
		)
		tabs.add_child(b)
	content_box.add_child(tabs)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_box.add_child(scroll)

	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 10)
	scroll.add_child(list)

	if _tab == 0:
		_build_queue(list)
	elif _tab == 1:
		_build_appeals(list)
	else:
		_build_rules(list)


func _build_queue(list: VBoxContainer) -> void:
	if YswsManager.fraud_queue.is_empty():
		var empty := Label.new()
		empty.text = "No flagged submissions in beest queue."
		list.add_child(empty)
		return

	var sub: Dictionary = YswsManager.fraud_queue[0]
	var trust: float = sub.get("trust", 5.0)
	var anomaly := "Idle gaps & simulated typing bursts" if trust < 4.0 else "Normal heartbeat distribution"

	var info := Label.new()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	info.text = "Project: %s by %s\nHours: %dh | AI: %d%% | TrustScore: %.1f / 10\nHeuristics: %s" % [
		sub["project"], sub["kid"], sub["hours"], sub["ai_pct"], trust, anomaly
	]
	list.add_child(info)

	var bar := ProgressBar.new()
	bar.max_value = 10.0
	bar.value = trust
	bar.show_percentage = false
	list.add_child(bar)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var verbs := [["Approve", 2, 0], ["Rereview", 0, 0], ["Flag (Block)", 4, -1], ["BAN (Permanent)", 5, -5]]
	for v in verbs:
		var btn := Button.new()
		btn.text = v[0]
		btn.pressed.connect(func():
			YswsManager.fraud_queue.remove_at(0)
			GameState.clout += v[1]
			GameState.community += v[2]
			_audits_done += 1
			SfxManager.play_click()
			_refresh()
		)
		row.add_child(btn)
	list.add_child(row)


func _build_appeals(list: VBoxContainer) -> void:
	var lbl := Label.new()
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.text = "DM Appeal from shipper404:\n\"I hope this message finds you well. I sincerely apologize for any inadvertent irregularities in my Hackatime telemetry.\""
	list.add_child(lbl)

	var btn_ban := Button.new()
	btn_ban.text = "AI-Written Appeal -> Permanent Ban (+5 Clout)"
	btn_ban.pressed.connect(func():
		GameState.clout += 5
		SfxManager.play_click()
		_refresh()
	)
	list.add_child(btn_ban)


func _build_rules(list: VBoxContainer) -> void:
	var rules := [
		"1. No scripts, bots, or simulated typing.",
		"2. [REDACTED]" if _audits_done < 2 else "2. New accounts start with lower trustScore.",
		"3. [REDACTED]" if _audits_done < 4 else "3. AI-written appeals result in permanent ban.",
	]
	for r in rules:
		var lbl := Label.new()
		lbl.text = r
		list.add_child(lbl)


func _close() -> void:
	GameState.pop_decision_lock()
	queue_free()
