extends Node2D

const GAPPY_ACTOR = preload("res://scenes/room/gappy_actor.tscn")

@export var walkable_bounds: Rect2 = Rect2(20, 48, 120, 56)
@onready var furniture_root: Node2D = $Furniture

var _actors: Dictionary = {}

func _ready() -> void:
	RosterManager.roster_changed.connect(_sync_actors)
	_sync_actors()

func _sync_actors() -> void:
	for g in _actors.keys():
		if not RosterManager.team.has(g):
			_actors[g].queue_free()
			_actors.erase(g)
	for g in RosterManager.team:
		if not _actors.has(g):
			var actor := GAPPY_ACTOR.instantiate()
			furniture_root.add_child(actor)
			actor.position = walkable_bounds.get_center()
			actor.setup(g, walkable_bounds)
			_actors[g] = actor
