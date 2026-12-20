extends Node2D

const GAPPY_ACTOR = preload("res://scenes/room/gappy_actor.tscn")

@export var walkable_bounds: Rect2 = Rect2(20, 48, 120, 56)
@onready var furniture_root: Node2D = $Furniture

var _actors: Dictionary = {}
var _modulate: CanvasModulate
func _ready() -> void:
	RosterManager.roster_changed.connect(_sync_actors)
	_sync_actors()
	ShopManager.furniture_bought.connect(_spawn_furniture)
	_modulate = CanvasModulate.new()
	add_child(_modulate)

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
			actor.clicked.connect(func(gd: GappyData):
				InboxManager.add_message(
					"%s (%s)" % [g.gappy_name, g.get_title()],
					"B:%d D:%d T:%d C:%d | Quirk: %s | Energy: %d/%d | Morale: %d%%" % [
						gd.build, gd.design, gd.talk, gd.care, gd.quirk, gd.energy, gd.max_energy, gd.morale
					] 
				)
			)
			_actors[g] = actor

func _spawn_furniture(item: Dictionary) -> void:
	if not ResourceLoader.exists(item["tex"]):
		return
	var spr := Sprite2D.new()
	spr.texture = load(item["tex"])
	spr.position = Vector2(
		randf_range(walkable_bounds.position.x, walkable_bounds.end.x),
		randf_range(walkable_bounds.position.y, walkable_bounds.end.y)
	)
	furniture_root.add_child(spr)

func _process(delta: float) -> void:
	var p := GameState.get_day_progress()
	if p < 0.6:
		_modulate.color = Color.WHITE
	elif p < 0.85:
		_modulate.color = Color.WHITE.lerp(Color(1, 0.85, 0.72), (p-0.6) / 0.25)
	else:
		_modulate.color = Color(1, 0.85, 0.72).lerp(Color(0.58, 0.64, 0.88), (p - .85) / .15)
