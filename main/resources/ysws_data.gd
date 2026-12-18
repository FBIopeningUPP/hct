class_name YswsData
extends Resource

@export var program_name: String = "Ship a Game"
@export var theme_name: String = "Game Dev"
@export var heat: float = 1.3
@export var prize_name: String = "Stickers"
@export var prize_cost: int = 5
@export var prize_pull: float = 1
@export var hours_required: int = 10
@export var budget: int = 500
@export var weeks_left: int = 2
@export var signpus: int = 0
@export var ships: int = 0

var pending_submissions: Array[Dictionary] = []
