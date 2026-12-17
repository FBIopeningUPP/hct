extends Control

const CONTRACT_MODAL = preload("res://scenes/ui/contract_modal.tscn")
@onready var overlay_layer: CanvasLayer = $OverlayLayer
@onready var btn_inbox: Button = $HUDLayer/ActionDock/BtnInbox
@onready var btn_contracts: Button = $HUDLayer/ActionDock/BtnContracts
@onready var btn_hire: Button = $HUDLayer/ActionDock/BtnHire
@onready var btn_shop: Button = $HUDLayer/ActionDock/BtnShop
@onready var btn_hcb: Button = $HUDLayer/ActionDock/BtnHCB
@onready var btn_ysws: Button = $HUDLayer/ActionDock/BtnYSWS
@onready var btn_events: Button = $HUDLayer/ActionDock/BtnEvents
@onready var btn_scrapbook: Button = $HUDLayer/ActionDock/BtnScrapbook


func _ready() -> void:
	GameState.org_level_changed.connect(_on_org_level_changed)
	_refresh_unlocked_tabs(GameState.org_level)
	btn_contracts.pressed.connect(_open_contracts)


func _on_org_level_changed(new_level: int, _level_name: String) -> void:
	_refresh_unlocked_tabs(new_level)


func _refresh_unlocked_tabs(level: int) -> void:
	btn_inbox.visible = true
	btn_contracts.visible = true
	btn_shop.visible = true
	btn_scrapbook.visible = true
	btn_hire.visible = level >= 2
	btn_hcb.visible = level >= 3
	btn_ysws.visible = level >= 4
	btn_events.visible = level >= 4

func _open_contracts() -> void:
	if overlay_layer.get_child_count() > 0:
		return
	overlay_layer.add_child(CONTRACT_MODAL.instantiate())
