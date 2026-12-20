extends PanelContainer

@onready var title_label: Label = $MarginContainer/VBoxContainer/Header/TitleLabel
@onready var btn_close: Button = $MarginContainer/VBoxContainer/Header/BtnClose
@onready var content_box: VBoxContainer = $MarginContainer/VBoxContainer/ContentBox

var _active_contract: ContractData= null
var _approach_mult: float = 1
var _approach_risk: float = 0
var _reply_good: bool = false
var _bugs_left: int = 0
var _bug_timer: float = 0
var _bug_bar: ProgressBar = null
var _bug_active: bool = false
var _stat_bonus: float = 1
func _ready() -> void:
	GameState.push_decision_lock()
	btn_close.pressed.connect(_close)
	_show_board()

func _process(delta: float) -> void:
	if not _bug_active:
		return
	
	_bug_timer -= delta
	if _bug_bar:
		_bug_bar.value = maxf(0, _bug_timer)
	if _bug_timer <= 0:
		_bug_active = false
		_show_result(false)

func _clear_content() -> void:
	for child in content_box.get_children():
		child.queue_free()

func _show_board() -> void:
	_clear_content()
	title_label.text = "Monday Contracts"
	
	if ContractManager.available_contracts.is_empty():
		var empty := Label.new()
		empty.text = "No contracts left this week. Wait for Monday!"
		content_box.add_child(empty)
		return
	
	for c in ContractManager.available_contracts:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		var info := Label.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var flag_txt := (" | " + c.red_flag) if c.red_flag != "" else ""
		info.text = "%s (%s) - $%d%s" % [c.title, c.client_name, c.pay, flag_txt]
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(info)
		
		var btn_go := Button.new()
		btn_go.text = "Take"
		btn_go.pressed.connect(_start_contract.bind(c))
		row.add_child(btn_go)
		
		var btn_skip := Button.new()
		btn_skip.text = "Skip"
		btn_skip.pressed.connect(func(): 
			ContractManager.decline_contract(c)
			_show_board()
		)
		row.add_child(btn_skip)
		content_box.add_child(row)

func _start_contract(c: ContractData) -> void:
	_active_contract = c
	btn_close.disabled = true
	_show_beat_1()

func _show_beat_1() -> void:
	_clear_content()
	title_label.text = "1/3 Approach: " + _active_contract.title
	
	var ask := Label.new()
	ask.text = _active_contract.ask_text
	ask.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content_box.add_child(ask)
	
	_stat_bonus = 1
	if not RosterManager.team.is_empty():
		var lead_opt := OptionButton.new()
		lead_opt.add_item("Lead: Banana (Founder, 1x)")
		for g in RosterManager.team:
			var st := g.build
			if _active_contract.required_stat == ContractData.StatType.DESIGN:
				st = g.design
			elif _active_contract.required_stat == ContractData.StatType.TALK:
				st = g.talk
			lead_opt.add_item("Lead: %s (Stat %d -> %.2fx)" % [g.gappy_name, st, 1.0 + st * 0.5])
		lead_opt.item_selected.connect(func(idx: int):
			if idx == 0:
				_stat_bonus = 1
			else:
				var g: GappyData = RosterManager.team[idx - 1]
				var st := g.build
				if _active_contract.required_stat == ContractData.StatType.DESIGN:
					st = g.design
				elif _active_contract.required_stat == ContractData.StatType.TALK:
					st = g.talk
				_stat_bonus = 1 + st * 0.5
		)
		content_box.add_child(lead_opt)
	
	var choices := [
		["Safe & Clean (100% pay, low risk)", 1, 0.05],
		["Fast (+25% pay, medium risk)", 1.25, 0.25],
		["Hacked Together (+45% pay, high risk)", 1.45, 0.45],
	]
	for ch in choices:
		var btn := Button.new()
		btn.text = ch[0]
		btn.pressed.connect(func():
			_approach_mult = ch[1]
			_approach_risk = ch[2]
			_show_beat_2()
		)
		content_box.add_child(btn)
		
func _show_beat_2() -> void:
	_clear_content()
	title_label.text = "2/3 Client Message"
	
	var msg := Label.new()
	msg.text = "%s says:\n\"%s\"" % [_active_contract.client_name, _active_contract.client_message]
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content_box.add_child(msg)
	
	var replies := ["Agree", "Push Back", "Ignore"]
	for i in replies.size():
		var btn := Button.new()
		btn.text = replies[i]
		btn.pressed.connect(func():
			_reply_good = (i == _active_contract.best_reply)
			_show_test_3()
		)
		content_box.add_child(btn)

func _show_test_3() -> void:
	_clear_content()
	title_label.text = "3/3 Squash the Bugs!"
	
	_bug_timer = 6
	_bugs_left = 5
	_bug_active = true
	
	_bug_bar = ProgressBar.new()
	_bug_bar.max_value = 6
	_bug_bar.value = 6
	_bug_bar.show_percentage = false
	content_box.add_child(_bug_bar)
	
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_box.add_child(grid)
	
	for i in 5:
		var bug := Button.new()
		bug.text = "BUG #%d" % (i + 1)
		bug.pressed.connect(func():
			bug.disabled = true
			bug.text = "FIXED"
			_bugs_left -= 1
			if _bugs_left <= 0:
				_bug_active = false
				_show_result(true)
		)
		grid.add_child(bug)

func _show_result(squashed_bug: bool) -> void:
	_clear_content()
	title_label.text = "Contract Complete"
	btn_close.disabled = false
	
	var roll := randf()
	var nightmare := (not squashed_bug) or (roll < _approach_risk and not _reply_good)
	
	var final_pay := _active_contract.pay
	var clout_gain := 5
	var summary := ""
	
	if nightmare:
		final_pay = int(final_pay * 0.5)
		clout_gain = -5
		summary = "Nightmare! Client ghosted half the invoice.\n+$%d | %d Clout" % [final_pay, clout_gain]
	elif _reply_good and squashed_bug:
		final_pay = int(final_pay * _approach_mult * _stat_bonus * 1.15)
		clout_gain = 10
		summary = "Perfect! Client loved it and tipped!\n+$%d | +%d Clout" % [final_pay, clout_gain]
	else:
		final_pay = int(final_pay * _approach_mult * _stat_bonus)
		summary = "Shipped OK!\n+$%d | +%d Clout" % [final_pay, clout_gain]
	
	var lbl := Label.new()
	lbl.text = summary
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content_box.add_child(lbl)
	
	var btn_collect := Button.new()
	btn_collect.text = "Collect & Close"
	btn_collect.pressed.connect(func():
		ContractManager.complete_contract(_active_contract, final_pay, clout_gain)
		_close()
	)
	content_box.add_child(btn_collect)

func _close() -> void:
	GameState.pop_decision_lock()
	queue_free()
	
	
	
