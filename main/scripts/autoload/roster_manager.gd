extends Node

signal roster_changed
signal payroll_resolved(paid: bool, amount: int)

const DESK_SETUP_COST: int = 150
const WEEKLY_PAYROLL_PER_GAPPIE: int = 200
const SPRITE_POOL: Array[String] = [
	"bakers_apprentice", "barber", "barista", "bookish_teen", "cat_lady",
	"doctor", "florist", "gardener_granny", "grandma", "grandpa",
	"guitar_teen", "ice_cream_vendor", "inventor", "jogger", "librarian_kid",
	"mayors_assistant", "mechanic", "nurse", "painter", "photographer",
	"postman", "potter", "ranger", "retired_sailor", "street_magician",
	"street_sweeper", "teacher", "toddler", "town_elder", "twin_boy",
	"twin_girl",
]
const SAMPLE_NAMES: Array[String] = [
	"ZACH", "JULIA", "KIRA", "DEVON", "MAYA", "ORION", "PRIYA", "NOAH", "SAGE", "LEO"
]

var team: Array[GappyData] = []
var hire_pool: Array[GappyData] = []

func _ready() -> void:
	GameState.week_ended.connect(_on_week_ended)
	GameState.org_level_changed.connect(_on_org_level_changed)
	GameState.day_passed.connect(_on_day_passed)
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

func _on_day_passed(_week: int, _day: int) -> void:
	if team.is_empty():
		return
	
	var regen_bonus := 0
	for item in ShopManager.owned_furniture:
		if item["category"] in ["Mood", "Social"]:
			regen_bonus += 1
	
	var quitters: Array[GappyData] = []
	for g in team:
		if g.quirk != "Relentless":
			g.energy = maxi(0, g.energy - 1)
		g.energy = mini(g.max_energy, g.energy + regen_bonus)
		g.morale = clampi(g.morale + regen_bonus * 3 - 2, 0, 100)
		
		if g.get_mood() == GappyData.Mood.BURNT_OUT and not g.is_founder_friend:
			if randf() < .25:
				quitters.append(g)
		
	for q in quitters:
		team.erase(q)
		InboxManager.add_message(
			"Farewell from %s" % q.gappy_name,
			"I'm too burnt out to keep shipping. Left my badge on the desk - %s" % q.gappy_name
		)
	
	roster_changed.emit()
