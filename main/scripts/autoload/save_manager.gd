extends Node

const SAVE_PATH: String = "user://hct_save.json"

func _ready() -> void:
	GameState.week_ended.connect(func(_w): save_game())

func save_game() -> void:
	var team_data: Array[Dictionary] = []
	for g in RosterManager.team:
		team_data.append({
			"name": g.gappy_name,
			"sprite": g.sprite_id,
			"role": g.role,
			"divison": g.division,
			"layer": g.layer,
			"level": g.level,
			"energy": g.energy,
			"morale": g.morale,
			"friend": g.is_founder_friend,
		})
	var payload := {
		"cash": GameState.cash,
		"total_earned": GameState.total_earned,
		"clout": GameState.clout,
		"community": GameState.community,
		"org_level": GameState.org_level,
		"week": GameState.week,
		"day": GameState.day,
		"room_tier": ContractManager.room_tier,
		"team": team_data,
	}
	
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(payload, "\t"))

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	
	var parsed = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	
	GameState.cash = int(parsed.get("cash", 150))
	GameState.total_earned = int(parsed.get("total_earned", 0))
	GameState.clout = int(parsed.get("clout", 0))
	GameState.community = int(parsed.get("community", 80))
	GameState.org_level = int(parsed.get("org_level", 1))
	GameState.week = int(parsed.get("week", 1))
	GameState.day = int(parsed.get("day", 0))
	ContractManager.room_tier = int(parsed.get("room_tier", 0))
	
	RosterManager.team.clear()
	for td in parsed.get("team", []):
		var g := GappyData.new()
		g.generate_from_name(td.get("name", "SAM"))
		g.sprite_id = td.get("sprite", "bookish_teen")
		g.role = int(td.get("role", 0))
		g.division = int(td.get("divison", 0))
		g.layer = int(td.get("layer", 1))
		g.level = int(td.get("level", 1))
		g.energy = int(td.get("energy", g.max_energy))
		g.morale = int(td.get("morale", 80))
		g.is_founder_friend = bool(td.get("friend", false))
		RosterManager.team.append(g)
	
	RosterManager.roster_changed.emit()
	GameState.time_changed.emit(GameState.week, GameState.day)
	return true

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func new_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	GameState.cash = 150
	GameState.total_earned = 0
	GameState.clout = 0
	GameState.community = 80
	GameState.org_level = 1
	GameState.week = 1
	GameState.day = 0
	GameState.set_speed(GameState.Speed.NORMAL)
	RosterManager.team.clear()
	RosterManager.refresh_hire_pool()
	ContractManager.room_tier = 0
	ContractManager.missed_rent_streak = 0
	ContractManager.refresh_monday_board()
	ShopManager.owned_furniture.clear()
	HcbManager.transactions.clear()
	HcbManager.pending_receipts.clear()
	for acc_id in HcbManager.accounts:
		HcbManager.accounts[acc_id]["balance"] = 0
	YswsManager.active_programs.clear()
	YswsManager.fraud_queue.clear()
	YswsManager.legacy_counts.clear()
	InboxManager.messages.clear()
	InboxManager.scrapbook_photos.clear()
	InboxManager.add_message(
		"Welcome to HCT",
		"You're one kid with a laptop and $150 Check contracts to fix Mrs. Maples site before sunday rent($60)"
	)
	InboxManager.inbox_updated.emit()
	InboxManager.scrapbook_updated.emit()
