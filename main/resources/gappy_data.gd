class_name GappyData
extends Resource


enum Role { ENGINEERING, DESIGN, MEDIA, EVENTS, HCB, WELCOMING }
enum Mood { HAPPY, NORMAL, TIRED, BURNT_OUT }
enum Layer {CONTRIBUTOR, GAPPIE, STAFF}
enum Division { HQ, YSWS, HCB, FRAUD_SQUAD, CREWS }

const LETTER_WEIGHTS: Dictionary = {
	"A": 4, "B": 3, "C": 3, "D": 2, "E": 2, "F": 2,
}

const QUIRKS: Array[String] = [
	"Night Owl",
	"Allergic to Meetings",
	"Relentless",
	"Gremlin Mode",
	"Reads the Docs",
	"Hates Water",
]

@export var gappy_name: String = "Alex"
@export var role: Role = Role.ENGINEERING
@export var sprite_id: String = "bookish_teen"
@export var is_founder_friend: bool = false

@export var build: int = 1
@export var design: int = 1
@export var talk: int = 1
@export var care: int = 1

@export var quirk: String = ""
@export var max_energy: int = 5
@export var energy: int = 5
@export var morale: int = 80
@export var xp: int = 0
@export var level: int = 1
@export var quiet_days_left: int = 0

@export var layer: Layer = Layer.CONTRIBUTOR
@export var division: Division = Division.HQ
@export var post_title: String = "Gappie"
@export var trust_score: float = 5

func generate_from_name(new_name: String) -> void:
	gappy_name = new_name.strip_edges()
	var upper := gappy_name.to_upper()
	
	var raw_b := 0
	var raw_d := 0
	var raw_t := 0
	var raw_c := 0
	var vowels := 0
	var seen := {}
	var dupes := 0
	
	for i in upper.length():
		var ch := upper[i]
		if ch < "A" or ch > "Z":
			continue
		if seen.has(ch):
			dupes += 1
		seen[ch] = true
		if ch in ["A", "E", "I", "O", "U"]:
			vowels += 1
		var pts: int = LETTER_WEIGHTS.get(ch, 1)
		if ch <= "G":
			raw_b += pts
		elif ch <= "N":
			raw_d += pts
		elif ch <= "U":
			raw_t += pts
		else:
			raw_c += pts
			
	build = clampi(raw_b, 1, 10)
	design = clampi(raw_d, 1, 10)
	talk = clampi(raw_t, 1, 10)
	care = clampi(raw_c, 1, 10)
	
	max_energy = clampi(4 + vowels, 4, 10)
	energy = max_energy
	
	if dupes > 0:
		quirk = QUIRKS[upper.hash() % QUIRKS.size()]
	else:
		quirk = "Steady"

func get_mood() -> Mood:
	if energy <= 0 or morale < 25:
		return Mood.BURNT_OUT
	if energy <= 2 or morale < 45:
		return Mood.TIRED
	if morale >= 75:
		return Mood.HAPPY
	return Mood.NORMAL

func get_title() -> String:
	match level: 
		2: return "Senior Gappie"
		3: return "Crew Lead"
		4: return "Legend"
		_: return "Gappie"
