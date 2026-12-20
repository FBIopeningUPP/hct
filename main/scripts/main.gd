extends Control
const ROOM_SCENES: Array[String] = [
	"res://scenes/room/room_bedroom.tscn",
	"res://scenes/room/room_garage.tscn",
	"res://scenes/room/room_office.tscn",
	"res://scenes/room/room_loft.tscn",
	"res://scenes/room/room_hq.tscn",
]
const NOTICE_MODAL = preload("res://scenes/ui/notice_modal.tscn")
const CONTRACT_MODAL = preload("res://scenes/ui/contract_modal.tscn")
const ROSTER_MODAL = preload("res://scenes/ui/roster_modal.tscn")
const SHOP_MODAL = preload("res://scenes/ui/shop_modal.tscn")
const HCB_MODAL = preload("res://scenes/ui/hcb_modal.tscn")
const YSWS_MODAL = preload("res://scenes/ui/ysws_modal.tscn")
const INFO_LIST_MODAL = preload("res://scenes/ui/info_list_modal.tscn")
const FRAUD_MODAL = preload("res://scenes/ui/fraud_modal.tscn")
const ENDING_MODAL = preload("res://scenes/ui/ending_modal.tscn")
const ROOM_GARAGE = preload("res://scenes/room/room_garage.tscn")
@onready var overlay_layer: CanvasLayer = $OverlayLayer
@onready var btn_inbox: Button = $HUDLayer/ActionDock/BtnInbox
@onready var btn_contracts: Button = $HUDLayer/ActionDock/BtnContracts
@onready var btn_hire: Button = $HUDLayer/ActionDock/BtnHire
@onready var btn_shop: Button = $HUDLayer/ActionDock/BtnShop
@onready var btn_hcb: Button = $HUDLayer/ActionDock/BtnHCB
@onready var btn_ysws: Button = $HUDLayer/ActionDock/BtnYSWS
@onready var btn_events: Button = $HUDLayer/ActionDock/BtnEvents
@onready var btn_scrapbook: Button = $HUDLayer/ActionDock/BtnScrapbook
@onready var room_viewport: SubViewport = $RoomViewportContainer/RoomViewport

var _ending_shown: bool = false
@onready var transition_rect: ColorRect = $OverlayLayer/TransitionRect

func _ready() -> void:
	SaveManager.load_game()
	GameState.org_level_changed.connect(_on_org_level_changed)
	_refresh_unlocked_tabs(GameState.org_level)
	btn_contracts.pressed.connect(_open_contracts)
	ContractManager.rent_resolved.connect(_on_rent_resolved)
	btn_hire.pressed.connect(_open_roster.bind(true))
	$HUDLayer/TopBar/MarginContainer/HBoxContainer/BtnTeam.pressed.connect(_open_roster.bind(false))
	btn_shop.pressed.connect(_open_shop)
	btn_hcb.pressed.connect(_open_hcb)
	btn_ysws.pressed.connect(_open_ysws)
	btn_inbox.pressed.connect(_open_info_modal.bind("inbox"))
	btn_scrapbook.pressed.connect(_open_info_modal.bind("scrapbook"))
	btn_events.pressed.connect(_open_info_modal.bind("events"))
	YswsManager.fraud_reported.connect(_on_fraud_reported)
	ShopManager.room_upgraded.connect(_on_room_upgraded)
	GameState.stats_changed.connect(_check_ending)
	YswsManager.ysws_disaster.connect(_on_ysws_disaster)
	if GameState.week == 1 and GameState.day == 0 and GameState.total_earned == 0:
		_show_notice("Controls", "WASD / Arrows: Move Banana\nE: interact (Desk / Gappie / Shop)\nSpace: Pause / Resume\n1 / 2 / 3: Speed 1x / 2x / 4x\nEsc: Close Modal")
	get_tree().set_auto_accept_quit(false)
		
func _on_org_level_changed(new_level: int, level_name: String) -> void:
	_refresh_unlocked_tabs(new_level)
	_show_notice("Level Up! Lv.%d %s" % [new_level,level_name], "New systems unlocked in your bottom dock!")


func _refresh_unlocked_tabs(level: int) -> void:
	btn_inbox.visible = true
	btn_contracts.visible = true
	btn_shop.visible = true
	btn_scrapbook.visible = true
	btn_hire.visible = level >= 2
	btn_hcb.visible = level >= 3
	btn_ysws.visible = level >= 4
	btn_events.visible = level >= 4

func _modal_open() -> bool:
	for child in overlay_layer.get_children():
		if child != transition_rect:
			return true
	return false

func _top_modal() -> Node:
	for i in range(overlay_layer.get_child_count() - 1, -1, -1):
		var child := overlay_layer.get_child(i)
		if child != transition_rect:
			return child
	return null

func _open_contracts() -> void:
	if _modal_open():
		return
	overlay_layer.add_child(CONTRACT_MODAL.instantiate())
	SfxManager.play_click()

func _on_rent_resolved(paid: bool, amount: int, skipped_streak: int) -> void:
	if paid:
		_show_notice("Sunday Night", "Paid weekly rent: -$%d.\nNew Monday contracts are on the board!" % amount)
	elif skipped_streak == 1:
		_show_notice("RED LETTER WARNING", "You couldn't pay $%d rent!\nPay next week or the landlord charges double." % amount)
	else:
		_show_notice("LANDLORD PENALTY", "Missed rent twice! Charged double: -$%d" % (amount * 2))


func _show_notice(title_text: String, body_text: String) -> void:
	var modal := NOTICE_MODAL.instantiate()
	overlay_layer.add_child(modal)
	modal.setup(title_text, body_text)

func _open_roster(hire_tab: bool) -> void:
	if _modal_open():
		return
	var modal := ROSTER_MODAL.instantiate()
	overlay_layer.add_child(modal)
	modal.open_tab(hire_tab)
	SfxManager.play_click()

func _open_shop() -> void:
	if _modal_open():
		return
	overlay_layer.add_child(SHOP_MODAL.instantiate())
	SfxManager.play_click() 

func _open_hcb() -> void:
	if _modal_open():
		return
	overlay_layer.add_child(HCB_MODAL.instantiate())
	SfxManager.play_click()

func _open_ysws() -> void:
	if _modal_open():
		return
	overlay_layer.add_child(YSWS_MODAL.instantiate())
	SfxManager.play_click()

func _open_info_modal(mode: String) -> void:
	if _modal_open():
		return
	var modal := INFO_LIST_MODAL.instantiate()
	overlay_layer.add_child(modal)
	modal.open_mode(mode)
	SfxManager.play_click()

func _on_fraud_reported(_sub: Dictionary) -> void:
	if _modal_open():
		return
	overlay_layer.add_child(FRAUD_MODAL.instantiate())

func _on_room_upgraded(new_tier: int, tier_name: String) -> void:
	var mat := transition_rect.material as ShaderMaterial
	if mat:
		var tw := create_tween()
		tw.tween_property(mat, "shader_parameter/factor", 1, .35)
		await tw.finished
	
	if new_tier >= 0 and new_tier < ROOM_SCENES.size():
		for child in room_viewport.get_children():
			child.queue_free()
		var scene := load(ROOM_SCENES[new_tier])
		room_viewport.add_child(scene.instantiate())
	
	if mat:
		var tw2 := create_tween()
		tw2.tween_property(mat, "shader_parameter/factor", 0, .35)
	
	_show_notice("Room Upgraded!", "Welcome to %s!" % tier_name)

func _on_ysws_disaster(ysws: YswsData, kind: String) -> void:
	if kind == "out_of_stock":
		GameState.cash -= 100
		_show_notice("YSWS Disaster!","%s prize supplier is out of stock! Paid $100 expedited shupping" % ysws.program_name)
	elif kind == "audit_200h":
		_show_notice("200h Submission!", "A kid submitted a 200 hour project to %s! Check your review queue." % ysws.program_name)
	else:
		GameState.community -= 3
		_show_notice("Sponsor Rename", "A sponsor asked to rename %s! (-3 Vibe)" % ysws.program_name)

func _check_ending() -> void:
	if _ending_shown:
		return
	if GameState.clout >= 1000 or ContractManager.missed_rent_streak >= 3:
		_ending_shown = true
		overlay_layer.add_child(ENDING_MODAL.instantiate())

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode == KEY_SPACE:
		if GameState.current_speed == GameState.Speed.PAUSED:
			GameState.set_speed(GameState.Speed.NORMAL)
		else:
			GameState.set_speed(GameState.speed.PAUSED)
	elif event.keycode == KEY_1:
		GameState.set_speed(GameState.Speed.NORMAL)
	elif event.keycode == KEY_2:
		GameState.set_speed(GameState.Speed.FAST)
	elif event.keycode == KEY_3:
		GameState.set_speed(GameState.Speed.ULTRA)
	elif event.keycode == KEY_E and not _modal_open():
		var room := room_viewport.get_child(0)
		var banana := room.find_child("Banana", true, false) as Node2D
		if banana == null:
			_open_contracts()
			return
		var desk := room.find_child("Desk", true, false) as Node2D
		if desk and banana.global_position.distance_to(desk.global_position) < 32:
			_open_contracts()
			return
		for child in room.find_child("Furniture", true, false).get_children():
			if child.has_signal("clicked") and banana.global_position.distance_to(child.global_position) < 28:
				_open_roster(false)
				return
		_open_shop()
	elif event.keycode == KEY_ESCAPE and _modal_open():
		var top := _top_modal()
		if top and top.has_method("_close"):
			top._close()
	elif event.keycode == KEY_M:
		SfxManager.toggle_mute()
		
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		SaveManager.save_game()
		get_tree().quit()
