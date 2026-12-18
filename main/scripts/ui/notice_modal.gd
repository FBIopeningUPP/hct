extends PanelContainer

@onready var title_label: Label = $MarginContainer/VBoxContainer/TitleLabel
@onready var body_label: Label = $MarginContainer/VBoxContainer/BodyLabel
@onready var btn_ok: Button = $MarginContainer/VBoxContainer/BtnOk

func _ready() -> void:
	GameState.push_decision_lock()
	btn_ok.pressed.connect(_close)

func setup(title_text: String, body_text: String) -> void:
	if not is_node_ready():
		await ready
	title_label.text = title_text
	body_label.text = body_text

func _close() -> void:
	GameState.pop_decision_lock()
	queue_free()
