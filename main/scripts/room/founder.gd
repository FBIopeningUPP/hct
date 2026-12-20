extends Sprite2D

const MOVE_SPEED: float = 52
const ANIM_FPS: float = 8
const IDLE_TEX = preload("res://assets/characters/modern_interiors/Adam_idle_anim_16x16.png")
const RUN_TEX = preload("res://assets/characters/modern_interiors/Adam_run_16x16.png")

@export var room_bounds: Rect2 = Rect2(16, 42, 136, 68)

var _timer: float = 0
var _frame_offset: int = 0
var _facing_start: int = 18
var _prompt: Label

func _ready() -> void:
	_prompt = Label.new()
	_prompt.position = Vector2(-24, -28)
	_prompt.add_theme_font_size_override("font_size", 8)
	_prompt.text = "[E] Shop"
	add_child(_prompt)
	
func _process(delta: float) -> void:
	if GameState.is_paused():
		return
	
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if input_dir == Vector2.ZERO:
		input_dir = Vector2(
			float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
			float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
		).normalized()
	
	if input_dir != Vector2.ZERO:
		texture = RUN_TEX
		position += input_dir * MOVE_SPEED * delta
		position.x = clampf(position.x, room_bounds.position.x, room_bounds.end.x)
		position.y = clampf(position.y, room_bounds.position.y, room_bounds.end.y)
		
		if absf(input_dir.x) > absf(input_dir.y):
			_facing_start = 0 if input_dir.x > 0 else 12
		else:
			_facing_start = 18 if input_dir.y > 0 else 6
	else:
		texture = IDLE_TEX
	
	_timer += delta * ANIM_FPS
	if _timer >= 1:
		_timer -= 1
		_frame_offset = (_frame_offset + 1) % 6
		frame = _facing_start + _frame_offset
	var desk := get_parent().find_child("Desk", false, false) as Node2D
	if desk and global_position.distance_to(desk.global_position) < 32:
		_prompt.text = "[E] Contracts"
	else:
		_prompt.text = "[E] Shop"
		for child in get_parent().get_children():
			if child.has_signal("clicked") and global_position.distance_to(child.global_position) < 28.0:
				_prompt.text = "[E] Team"
				break
	var cam := get_parent().get_parent().find_child("Camera2D", false, false) as Camera2D
	if cam:
		cam.position = cam.position.lerp(position, 6 * delta)
