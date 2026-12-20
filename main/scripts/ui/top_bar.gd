extends PanelContainer

@onready var cash_label: Label = $MarginContainer/HBoxContainer/CashLabel
@onready var clout_label: Label = $MarginContainer/HBoxContainer/CloutLabel
@onready var community_label: Label = $MarginContainer/HBoxContainer/CommunityLabel
@onready var level_label: Label = $MarginContainer/HBoxContainer/LevelLabel
@onready var day_label: Label = $MarginContainer/HBoxContainer/TimeBox/DayLabel
@onready var day_progress: ProgressBar = $MarginContainer/HBoxContainer/TimeBox/DayProgress

@onready var btn_pause: Button = $MarginContainer/HBoxContainer/SpeedBox/BtnPause
@onready var btn_1x: Button = $MarginContainer/HBoxContainer/SpeedBox/Btn1x
@onready var btn_2x: Button = $MarginContainer/HBoxContainer/SpeedBox/Btn2x
@onready var btn_4x: Button = $MarginContainer/HBoxContainer/SpeedBox/Btn4x
@onready var btn_team: Button = $MarginContainer/HBoxContainer/BtnTeam

func _ready() -> void:
	GameState.stats_changed.connect(_refresh_stats)
	GameState.time_changed.connect(_refresh_time)
	GameState.speed_changed.connect(_refresh_speed_buttons)
	RosterManager.roster_changed.connect(_refresh_team)
	
	btn_pause.pressed.connect(func(): GameState.set_speed(GameState.Speed.PAUSED))
	btn_1x.pressed.connect(func(): GameState.set_speed(GameState.Speed.NORMAL))
	btn_2x.pressed.connect(func(): GameState.set_speed(GameState.Speed.FAST))
	btn_4x.pressed.connect(func(): GameState.set_speed(GameState.Speed.ULTRA))
	
	_refresh_stats()
	_refresh_time(GameState.week, GameState.day)
	_refresh_speed_buttons(GameState.current_speed)
	_refresh_team()
	
func _process(delta: float) -> void:
	day_progress.value = GameState.get_day_progress()

func _refresh_stats() -> void:
	cash_label.text = "$%d" % GameState.cash
	clout_label.text = "Clout: %d" % GameState.clout
	community_label.text = "Vibe: %d%%" % GameState.community
	if GameState.community >= 70:
		community_label.add_theme_color_override("font_color", Color(0.55, 0.95, 0.65))
	elif GameState.community >= 40:
		community_label.add_theme_color_override("font_color", Color(1, 0.82, 0.45))
	else:
		community_label.add_theme_color_override("font_color", Color(1, 0.4, 0.4))
		community_label.text = "Vibe: %d%% (CORP)" % GameState.community
	level_label.text = "Lv.%d %s" % [GameState.org_level, GameState.get_org_level_name()]

func _refresh_time(week: int, _day: int) -> void:
	day_label.text = "W%d · %s" % [week, GameState.get_day_name()]

func _refresh_speed_buttons(active_speed: GameState.Speed) -> void:
	btn_pause.button_pressed = (active_speed == GameState.Speed.PAUSED) or GameState.is_paused()
	btn_1x.button_pressed = active_speed == GameState.Speed.NORMAL
	btn_2x.button_pressed = active_speed == GameState.Speed.FAST
	btn_4x.button_pressed = active_speed == GameState.Speed.ULTRA

func _refresh_team() -> void:
	btn_team.text = "Team (%d)" % (1 + RosterManager.team.size())
