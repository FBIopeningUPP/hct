extends PanelContainer

@onready var title_label: Label = $MarginContainer/VBoxContainer/Header/TitleLabel
@onready var btn_close: Button = $MarginContainer/VBoxContainer/Header/BtnClose
@onready var content_box: VBoxContainer = $MarginContainer/VBoxContainer/ContentBox

var _showing_receipts: bool = false
var _wrong_streak: int = 0

func _ready() -> void:
	GameState.push_decision_lock()
	btn_close.pressed.connect(_close)
	HcbManager.ledger_updated.connect(_refresh)
	_refresh()

func _clear_content() -> void:
	for child in content_box.get_children():
		child.queue_free()

func _refresh() -> void:
	_clear_content()
	title_label.text = "Virtual HCB (7% Fiscal Fee)"
	
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	
	var btn_acc := Button.new()
	btn_acc.text = "Accounts"
	btn_acc.pressed.connect(func():
		_showing_receipts = false
		_refresh()
	)
	tabs.add_child(btn_acc)
	
	var btn_rec := Button.new()
	btn_rec.text = "Receipts (%d)" % HcbManager.pending_receipts.size()
	btn_rec.pressed.connect(func():
		_showing_receipts = true
		_refresh()
	)
	tabs.add_child(btn_rec)
	content_box.add_child(tabs)
	
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_box.add_child(scroll)
	
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 8)
	scroll.add_child(list)
	
	if _showing_receipts:
		_build_receipts(list)
	else:
		_build_accounts(list)

func _build_accounts(list: VBoxContainer) -> void:
	var hq := Label.new()
	hq.text = "HQ Wallet: $%d" % GameState.cash
	list.add_child(hq)

	for acc_id in HcbManager.accounts:
		var acc: Dictionary = HcbManager.accounts[acc_id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		
		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.text = "%s: $%d" % [acc["name"], acc["balance"]]
		row.add_child(lbl)
		
		var btn_100 := Button.new()
		btn_100.text = "+$100"
		btn_100.disabled = GameState.cash < 100
		btn_100.pressed.connect(func(): HcbManager.transfer_to_account(acc_id, 100))
		row.add_child(btn_100)
		
		var btn_500 := Button.new()
		btn_500.text = "+$500"
		btn_500.disabled = GameState.cash < 500
		btn_500.pressed.connect(func(): HcbManager.transfer_to_account(acc_id, 500))
		row.add_child(btn_500)
		
		var btn_out := Button.new()
		btn_out.text = "-$100"
		btn_out.disabled = acc["balance"] < 100
		btn_out.pressed.connect(func(): HcbManager.withdraw_to_hq(acc_id, 100))
		row.add_child(btn_out)
		
		list.add_child(row)

func _build_receipts(list: VBoxContainer) -> void:
	if HcbManager.pending_receipts.is_empty():
		var empty := Label.new()
		empty.text = "All receipts tagged! HCB is happy"
		list.add_child(empty)
		return
	
	var tx: Dictionary = HcbManager.pending_receipts[0]
	var lbl := Label.new()
	lbl.text = "Tag this transaction:\n%s ($%d)" % [tx["desc"], absi(tx["amount"])]
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	list.add_child(lbl)
	
	var tags := ["Tools", "Food", "Sponsor", "Weird"]
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	for t in tags:
		var btn := Button.new()
		btn.text = t
		btn.pressed.connect(func():
			if t == tx["tag"]:
				_wrong_streak = 0
				HcbManager.pending_receipts.remove_at(0)
			else:
				_wrong_streak += 1
				if _wrong_streak >= 3:
					_wrong_streak = 0
					GameState.clout -= 1
			_refresh()
		)
		row.add_child(btn)
		var btn_skip := Button.new()
		btn_skip.text = "Tag Later"
		btn_skip.pressed.connect(func():
			if HcbManager.pending_receipts.size() > 1:
				HcbManager.pending_receipts.append(HcbManager.pending_receipts.pop_front())
			_refresh()
		)
	list.add_child(row)

func _close() -> void:
	GameState.pop_decision_lock()
	queue_free()
