extends Node

signal roster_changed
signal payroll_resolved(paid: bool, amount: int)

const DESK_SETUP_COST: int = 150
const WEEKLY_PAYROLL_PER_GAPPIE: int = 200
const SPRITE_POOL: Array[String] = [
	"bookish_teen", "barista", "florist", "bakers_apprentice", "doctor", "gardener_granny"
]
const SAMPLE_NAMES: Array[String] = [
	"ZACH", "JULIA", "KIRA", "DEVON", "MAYA", "ORION", "PRIYA", "NOAH", "SAGE", "LEO"
]

var team: Array[GappyData] = []
var hire_pool: Array[GappyData] = []

func _ready() -> void:
	GameState.week_ended.connect(_on_week_ended)
	GameState.org_level_changed.connect(_on_org_level_changed)
	refresh_hire_pool()

func refresh_hire_pool() -> void:
	hire_pool.clear()
	for i in 3:
		var g := GappyData.new()
		g.generate_from_name(SAMPLE_NAMES.pick_random())
		g.sprite_id = SPRITE_POOL.pick_random()
		g.role = randi() % GappyData.Role.size()
		g.layer = GappyData.Layer.CONTRIBUTOR
		g.trust_score = randf_range(4, 7.5)
		hire_pool.append(g)
	roster_changed.emit()
	
func hire_gappy(g: GappyData) -> bool:
	if GameState.cash < DESK_SETUP_COST:
		return false
	GameState.cash -= DESK_SETUP_COST
	g.layer = GappyData.Layer.GAPPIE
	hire_pool.erase(g)
	team.append(g)
	roster_changed.emit()
	return true
	
func rename_gappy(g: GappyData, new_name: String) -> void:
	if new_name.strip_edges() == "":
		return
	g.generate_from_name(new_name)
	roster_changed.emit()

func fire_gappy(g: GappyData) -> bool:
	if g.is_founder_friend:
		return false
	team.erase(g)
	GameState.community -= 8
	roster_changed.emit()
	return true

func get_weekly_payroll() -> int:
	return team.size() * WEEKLY_PAYROLL_PER_GAPPIE

func _on_org_level_changed(new_level: int, _name: String) -> void:
	if new_level == 2 and team.is_empty():
		var friend := GappyData.new()
		friend.generate_from_name("SAM")
		friend.sprite_id = "bookish_teen"
		friend.is_founder_friend = true
		friend.layer = GappyData.Layer.GAPPIE
		friend.post_title = "Day-One Friend"
		team.append(friend)
		roster_changed.emit()

func _on_week_ended(_finished_week: int) -> void:
	var payroll := get_weekly_payroll()
	if payroll > 0:
		if GameState.cash >= payroll:
			GameState.cash -= payroll
			payroll_resolved.emit(true, payroll)
		else:
			GameState.cash -= payroll
			for g in team:
				g.morale = maxi(0, g.morale - 15)
			payroll_resolved.emit(false, payroll)
	refresh_hire_pool()
