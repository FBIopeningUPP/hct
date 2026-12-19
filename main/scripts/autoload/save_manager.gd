extends Node

const SAVE_PATH: String = "user://hct_save.json"

func _ready() -> void:
	GameState.week_ended. connect(func(_w): save_game())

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
	if typeof(parsed) != JSON.parse_string(f.get_as_text()):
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
