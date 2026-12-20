extends Node2D
signal clicked(gappy: GappyData)
const WALKS_SPEED: float = 28
const ANIM_FPS: float = 6

@onready var sprite: Sprite2D = $Sprite
@onready var emote: Sprite2D = $Emote

var data: GappyData
var room_bounds: Rect2 = Rect2(20, 48, 120, 56)

var _target: Vector2
var _wait_timer: float = 1
var _anim_timer: float = 0
var _frame_col: int = 0

func _ready() -> void:
	$ClickArea.pressed.connect(func():
		if data:
			clicked.emit(data)
	)

func setup(gappy_data: GappyData, bounds: Rect2) -> void:
	data = gappy_data
	room_bounds = bounds
	if not is_node_ready():
		await ready
	
	var sheet_path := "res://assets/characters/villagers/walk_idle/%s/%s_walk_idle_sheet.png" % [data.sprite_id, data.sprite_id]
	if ResourceLoader.exists(sheet_path):
		sprite.texture = load(sheet_path)
	
	_pick_new_target()
	_refresh_emote()

func _process(delta: float) -> void:
	if GameState.is_paused() or data == null:
		return
	
	var spd := float(GameState.current_speed)
	if _wait_timer > 0:
		_wait_timer -= delta * spd
		sprite.frame = 0
		if _wait_timer <= 0:
			_pick_new_target()
		return
	
	var diff := _target - position
	if diff.length() < 2:
		_wait_timer = randf_range(1.5, 4)
		_refresh_emote()
		return
	
	var dir := diff.normalized()
	position += dir * WALKS_SPEED * delta * spd
	_animate_walk(dir, delta * spd)

func _animate_walk(dir: Vector2, dt: float) -> void:
	var row := 0
	if absf(dir.x) > absf(dir.y):
		row = 2 if dir.x > 0 else 1
	else:
		row = 0 if dir.y > 0 else 3
	
	_anim_timer += dt * ANIM_FPS
	if _anim_timer >= 1:
		_anim_timer -= 1
		_frame_col = (_frame_col + 1) % 6
	sprite.frame = row * 6 + _frame_col

func _pick_new_target() -> void:
	_target = Vector2(
		randf_range(room_bounds.position.x, room_bounds.end.x),
		randf_range(room_bounds.position.y, room_bounds.end.y)
	)

func _refresh_emote() -> void:
	var mood := data.get_mood()
	var emote_path := ""
	match mood:
		GappyData.Mood.TIRED:
			emote_path = "res://assets/ui/villagers_ui/emotes/emote_coffee.png"
		GappyData.Mood.BURNT_OUT:
			emote_path = "res://assets/ui/villagers_ui/emotes/emote_annoyed.png"
		GappyData.Mood.HAPPY:
			emote_path = "res://assets/ui/villagers_ui/emotes/emote_check.png"
	
	if emote_path != "" and ResourceLoader.exists(emote_path):
		emote.texture = load(emote_path)
		emote.visible = true
	else:
		emote.visible = false
