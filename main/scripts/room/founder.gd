extends Sprite2D

const ANIM_FPS: float = 6
const DOWN_START_FRAME: int = 18
const FRAME_COUNT: int = 6

var _timer: float = 0
var _frame_offset: int = 0

func _process(delta: float) -> void:
	if GameState.is_paused():
		return
	
	_timer += delta * ANIM_FPS * float(GameState.current_speed)
	if _timer >= 1:
		_timer -= 1
		_frame_offset = (_frame_offset + 1) % FRAME_COUNT
		frame = DOWN_START_FRAME + _frame_offset
