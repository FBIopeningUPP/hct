extends Node

signal inbox_updated
signal scrapbook_updated

var messages: Array[Dictionary] = []
var scrapbook_photos: Array[Dictionary] = []

func _ready() -> void:
	GameState.org_level_changed.connect(_on_level_up)
	YswsManager.ysws_shipped.connect(_on_ysws_shipped)
	GameState.week_ended.connect(_on_week_ended)
	
	add_message(
		"Welcome to HCT",
		"You're one kid with a laptop and $150 Check contracts to fix Mrs. Maples site before sunday rent($60)"
	)

func add_message(title_text: String, body_text: String, reward_cash: int = 0, community_delta: int = 0) -> void:
	messages.push_front({
		"title": title_text,
		"body": body_text,
		"read": false,
		"reward_cash": reward_cash,
		"community_delta": community_delta,
		"claimed": false,
	})
	inbox_updated.emit()

func capture_scrapbook(caption: String) -> void:
	var img := get_viewport().get_texture().get_image()
	if img == null:
		return
	var tex := ImageTexture.create_from_image(img)
	scrapbook_photos.push_front({"caption": caption, "tex": tex})
	scrapbook_updated.emit()

func _on_level_up(new_level: int, level_name: String) -> void:
	capture_scrapbook("Lv.%d - %s" % [new_level, level_name])
	if new_level == 4:
		add_message("The $100k Letter", "You hit six figures! YSWS and events are now unlocked. Ship something weird to teenagers")
	elif new_level == 6:
		add_message("Rival Alert: Build Club", "Build Club just launched down the street. thre eyeing your sponsors and best gappes")

func _on_ysws_shipped(program: YswsData, clout_gained: int) -> void:
	capture_scrapbook("Shipped %s (%d ships)" % [program.program_name, program.ships])
	add_message("YSWS Shipped: %s" % program.program_name, "%d teens shipped! +%d Clout." % [program.ships, clout_gained])

func _on_week_ended(finished_week: int) -> void:
	if GameState.clout >= 100 and randf() < 0.5:
		add_message(
			"Sponsor Offer: RamenCo",
			"RamenCo offers $1,500 if you put their logo on your next prize. (-5 Vibe)",
			1500,
			-5
		)
	elif finished_week >= 2 and randf() < 0.4:
		add_message("Weekly Digest", "Week %d wrapped up. Keep Shipping!" % finished_week)
		
