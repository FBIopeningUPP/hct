extends Node

signal ysws_updated
signal ysws_shipped(program: YswsData, clout_gained: int)
signal fraud_reported(sub: Dictionary)
signal ysws_disaster(ysws: YswsData, kind: String)
const THEMES: Array[Dictionary] = [
	{ "name": "Ship a Game", "heat": 1.4 },
	{ "name": "Ship a Website", "heat": 1.4},
	{ "name": "Ship a Bot", "heat": 1.4},
	{ "name": "Ship a Hardware", "heat": 1.4},
	{ "name": "Ship a Art", "heat": 1.4},
	{ "name": "Ship something Weird", "heat": 1.4},
	{ "name": "Ship a Zine", "heat": 1.1},
	{ "name": "Ship a PCB", "heat": 1.5},
	{ "name": "Ship a CLI Tool", "heat": 1.2},
	{ "name": "Ship a Shader", "heat": 1.3},
	{ "name": "Ship a Chrome Ext", "heat": 1.4},
	{ "name": "Ship a Music Synth", "heat": 1.6},
]

const PRIZES: Array[Dictionary] = [
	{"name": "Stickers", "cost": 5, "pull": 0.9},
	{"name": "Shirt", "cost": 20, "pull": 0.9},
	{"name": "Books", "cost": 30, "pull": 0.9},
	{"name": "Keyboard", "cost": 60, "pull": 0.9},
	{"name": "3D Printer", "cost": 150, "pull": 0.9},
	{"name": "Console", "cost": 300, "pull": 0.9},
]

var active_programs: Array[YswsData] = []
var legacy_counts: Dictionary = {}
var fraud_queue: Array[Dictionary] = []

func _ready() -> void:
	GameState.day_passed.connect(_on_day_passed)
	GameState.week_ended.connect(_on_week_ended)

func get_max_slots() -> int:
	if GameState.org_level < 4: return 0
	if GameState.org_level == 4: return 1
	if GameState.org_level == 5: return 2
	if GameState.org_level == 6: return 3
	if GameState.org_level == 7: return 4
	return 5

func launch_ysws(data: YswsData) -> bool:
	if active_programs.size() >= get_max_slots():
		return false
	if GameState.cash < 200:
		return false
	GameState.cash -= 200
	if legacy_counts.get(data.theme_name, 0) >= 3:
		data.heat += .2
	active_programs.append(data)
	ysws_updated.emit()
	return true
	
func review_submissions(ysws: YswsData, sub: Dictionary, action: int) -> void:
	ysws.pending_submissions.erase(sub)
	if action == 0:
		if sub["is_slop"]:
			GameState.clout -= 3
		else:
			ysws.ships += 1
			ysws.budget = maxi(0, ysws.budget - ysws.prize_cost)
			GameState.clout += int(maxf(1, float(ysws.hours_required)/5))
	elif action == 1:
		if not sub["is_slop"] and sub["hours"] >= 20:
			GameState.clout -= 4
	elif action == 2:
		GameState.clout += 1
	elif action == 3:
		fraud_queue.append(sub)
		fraud_reported.emit(sub)
	ysws_updated.emit()

func _on_day_passed(_week: int, _day: int) -> void:
	for ysws in active_programs:
		var gain := int(round(4 * ysws.heat * ysws.prize_pull * (1 + GameState.clout / 500)))
		ysws.signups += maxi(1, gain)
		if ysws.pending_submissions.size () < 4 and randf() < 0.65:
			var is_slop:= randf() < 0.3
			ysws.pending_submissions.append({
			"kid": "shipper%d" % randi_range(100, 999),
			"project": "%s #%d" % [ysws.theme_name, randi_range(1, 99)],
			"hours": randi_range(2, 6) if is_slop else randi_range(ysws.hours_required, ysws.hours_required + 15),
			"ai_pct": randi_range(40, 90) if is_slop else randi_range(0, 20),
			"is_slop": is_slop,
			"trust": randf_range(1.5, 3.8) if is_slop else randf_range(5, 9.5),
		})
		if randf() < 0.15:
			ysws_disaster.emit(ysws, ["out_of_stock", "audit_200h", "sponsor_rename"].pick_random())
	if not active_programs.is_empty():
		ysws_updated.emit()

func _on_week_ended(_finished_week: int) -> void:
	var finished: Array[YswsData] = []
	for ysws in active_programs:
		ysws.weeks_left -= 1
		if ysws.weeks_left <= 0:
			finished.append(ysws)
	
	for ysws in finished:
		active_programs.erase(ysws)
		legacy_counts[ysws.theme_name] = legacy_counts.get(ysws.theme_name, 0) + 1
		var clout_bonus := ysws.ships * 3 + 15
		GameState.clout += clout_bonus
		ysws_shipped.emit(ysws, clout_bonus)
		if ysws.ships > 0:
			var top_shipper := GappyData.new()
			top_shipper.generate_from_name("shipped%d" % randi_range(100, 999))
			top_shipper.sprite_id = RosterManager.SPRITE_POOL.pick_random()
			top_shipper.layer = GappyData.Layer.CONTRIBUTOR
			RosterManager.hire_pool.append(top_shipper)
			RosterManager.roster_changed.emit()
	
	if not finished.is_empty():
		ysws_updated.emit()

func hype_ysws(ysws: YswsData) -> bool:
	if GameState.cash < 100:
		return false
	GameState.cash -= 100
	ysws.signups += 25
	GameState.clout += 5
	ysws_updated.emit()
	return true
