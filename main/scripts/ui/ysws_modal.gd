extends PanelContainer

@onready var title_label: Label = $MarginContainer/VBoxContainer/Header/TitleLabel
@onready var btn_close: Button = $MarginContainer/VBoxContainer/Header/BtnClose
@onready var content_box: VBoxContainer = $MarginContainer/VBoxContainer/ContentBox

var _showing_wizard: bool = false
var _sel_theme: int = 0
var _sel_prize: int = 0
var _sel_hours: int = 10
var _sel_weeks: int = 2

func _ready() -> void:
	GameState.push_decision_lock()
	btn_close.pressed.connect(_close)
	YswsManager.ysws_updated.connect(_refresh)
	_refresh()

func _clear_content() -> void:
	for child in content_box.get_children():
		child.queue_free()

func _refresh() -> void:
	_clear_content()
	title_label.text = "YSWS (%d/%d slots)" % [YswsManager.active_programs.size(), YswsManager.get_max_slots()]
	
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	
	var btn_live := Button.new()
	btn_live.text = "Live & Review"
	btn_live.pressed.connect(func():
		_showing_wizard = false
		_refresh()
	)
	tabs.add_child(btn_live)
	
	var btn_new := Button.new()
	btn_new.text = "+ New YSWS($200)"
	btn_new.pressed.connect(func():
		_showing_wizard = true
		_refresh()
	)
	tabs.add_child(btn_new)
	content_box.add_child(tabs)
	
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content_box.add_child(scroll)
	
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 0)
	scroll.add_child(list)
	
	if _showing_wizard:
		_build_wizard(list)
	else:
		_build_dashboard(list)

func _build_dashboard(list: VBoxContainer) -> void:
	if YswsManager.active_programs.is_empty():
		var empty := Label.new()
		empty.text = "No active YSWS. Click '+ New YSWS' to launch one!"
		list.add_child(empty)
		return
	
	for ysws in YswsManager.active_programs:
		var hdr := Label.new()
		hdr.text = "%s (%s) - %s signups | %s ships | $%d left | %dw left" % [ysws.program_name, ysws.prize_name, ysws.signups, ysws.ships, ysws.budget, ysws.weeks_left]
		hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		list.add_child(hdr)
		
		var btn_hype := Button.new()
		btn_hype.text = "Hype Post ($100 -> +25 signups, +5 Clout)"
		btn_hype.disabled = GameState.cash < 100
		btn_hype.pressed.connect(func(): YswsManager.hype_ysws(ysws))
		list.add_child(btn_hype)
		
		for sub in ysws.pending_submissions:
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 4)
			
			var best_care := 0
			for g in RosterManager.team:
				best_care = maxi(best_care, g.care)
			var hint := ""
			if best_care >= 4:
				hint = " | Hint: SUS!" if sub["is_slop"] else " | Hint: Legit"
			
			var info := Label.new()
			info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info.text = "%s: %s (%dh, %d%% AI)%s" % [sub["kid"], sub["project"], sub["hours"], sub["ai_pct"], hint]
			row.add_child(info)
			
			var actions := [["Approve", 0], ["Reject", 1], ["Ask+", 2], ["Flag", 3]]
			for a in actions:
				var btn := Button.new()
				btn.text = a[0]
				btn.pressed.connect(func(): YswsManager.review_submissions(ysws, sub, a[1]))
				row.add_child(btn)
			list.add_child(row)


func _build_wizard(list: VBoxContainer) -> void:
	var t_opt := OptionButton.new()
	for t in YswsManager.THEMES:
		t_opt.add_item("%s (Heat %.1fx)" % [t["name"], t["heat"]])
	t_opt.selected = _sel_theme
	t_opt.item_selected.connect(func(idx: int): _sel_theme = idx)
	list.add_child(t_opt)
	
	var p_opt := OptionButton.new()
	for p in YswsManager.PRIZES:
		p_opt.add_item("%s ($%d)" % [p["name"], p["cost"]])
	p_opt.selected = _sel_prize
	p_opt.item_selected.connect(func(idx: int): _sel_prize = idx)
	list.add_child(p_opt)
	
	var h_lbl := Label.new()
	h_lbl.text = "Hours Required: %dh" % _sel_hours
	list.add_child(h_lbl)
	
	var h_slider := HSlider.new()
	h_slider.min_value = 4
	h_slider.max_value = 30
	h_slider.value = _sel_hours
	h_slider.value_changed.connect(func(v: float): 
		_sel_hours = int(v) 
		h_lbl.text = "Hours Required: %dh" % _sel_hours
	)
	list.add_child(h_slider)
	
	var btn_launch := Button.new()
	btn_launch.text = "Launch YSWS ($200)"
	btn_launch.disabled = GameState.cash < 200 or YswsManager.active_programs.size() >= YswsManager.get_max_slots()
	btn_launch.pressed.connect(func():
		var t: Dictionary = YswsManager.THEMES[_sel_theme]
		var p: Dictionary = YswsManager.PRIZES[_sel_prize]
		var data := YswsData.new()
		data.program_name = t["name"]
		data.theme_name = t["name"]
		data.heat = t["heat"]
		data.prize_name = p["name"]
		data.prize_cost = p["cost"]
		data.prize_pull = p["pull"]
		data.hours_required = _sel_hours
		data.weeks_left = _sel_weeks
		if YswsManager.launch_ysws(data):
			_showing_wizard = false
			_refresh()
	)
	list.add_child(btn_launch)
	
func _close() -> void:
	GameState.pop_decision_lock()
	queue_free()
