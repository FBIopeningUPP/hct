extends Node

signal stats_changed
signal time_changed(week: int, day: int)
signal speed_changed(new_speed: Speed)
signal day_passed(week: int, day: int)
signal week_ended(week: int)
signal org_level_changed(new_level: int, level_name: String)

enum Speed {
	PAUSED = 0,
	NORMAL = 1,
	FAST = 2,
	ULTRA = 4,
}

const DAY_NAMES: Array[String] = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
const SECONDS_PER_DAY: float = 20

const ORG_LEVEL_NAMES: Dictionary = {
	1: "Desk Rat",
	2: "Side Hustle",
	3: "Incorporated",
	4: "The Turn",
	5: "Hype Machine",
	6: "The Loft",
	7: "Scale",
	8: "The Summit",
	9: "Legacy",
}

var cash: int = 150:
	set(value):
		cash = value
		stats_changed.emit()
		_check_level_ups()

var total_earned: int = 0

var clout: int = 0:
	set(value):
		clout = clampi(value, 0, 1000)
		stats_changed.emit()
		_check_level_ups()

var community: int = 80:
	set(value):
		community = clampi(value, 0, 100)
		stats_changed.emit()

var org_level: int = 1:
	set(value):
		var clamped := clampi(value, 1, 9)
		if clamped != org_level:
			org_level = clamped
			org_level_changed.emit(org_level, get_org_level_name())
			stats_changed.emit()

var week: int = 1
var day: int = 0
var current_speed: Speed = Speed.NORMAL
var _decision_locks: int = 0
var _day_timer: float = 0

func _process(delta: float) -> void:
	if is_paused():
		return
	_day_timer += delta * float(current_speed)
	if _day_timer >= SECONDS_PER_DAY:
		_day_timer -= SECONDS_PER_DAY
		_advance_day()

func _advance_day() -> void:
	day += 1
	if day >= 7:
		day = 0
		var finished_week := week
		week += 1
		week_ended.emit(finished_week)
	time_changed.emit(week, day)
	day_passed.emit(week, day)

func is_paused() -> bool:
	return current_speed == Speed.PAUSED or _decision_locks > 0
	
func set_speed(new_speed: Speed) -> void:
	current_speed = new_speed
	speed_changed.emit(current_speed)

func push_decision_lock() -> void:
	_decision_locks += 1
	speed_changed.emit(current_speed)

func pop_decision_lock() -> void:
	_decision_locks = maxi(0, _decision_locks - 1)
	speed_changed.emit(current_speed)

func add_cash(amount: int) -> void:
	if amount > 0:
		total_earned += amount
	cash += amount

func get_day_name() -> String:
	return DAY_NAMES[day]

func get_day_progress() -> float:
	return clampf(_day_timer / SECONDS_PER_DAY, 0, 1)

func get_org_level_name() -> String:
	return ORG_LEVEL_NAMES.get(org_level, "Unknown")

func _check_level_ups() -> void:
	if org_level == 1 and total_earned >= 2000:
		org_level = 2
	elif org_level == 2 and cash >= 10000 and clout >= 100:
		org_level = 3
	elif org_level == 3 and cash >= 100000:
		org_level = 4
	elif org_level == 4 and clout >= 150:
		org_level = 5
	elif org_level == 5 and clout >= 250:
		org_level = 6
	elif org_level == 6 and clout >= 400:
		org_level = 7
	elif org_level == 7 and clout >= 700:
		org_level = 8
	elif org_level == 8 and clout >= 1000:
		org_level = 9
