class_name GateLever
extends Node2D
## Slash-activated lever that opens a connected shortcut gate.

signal activated

@export var target_gate: Node2D
@export var gate_lift_distance: float = 84.0
@export var flag_name: String = "ruins_shortcut_open"

@onready var arm: Node2D = $Arm
@onready var tip: ColorRect = $Arm/Tip
@onready var hurtbox: Hurtbox = $Hurtbox

var _is_activated: bool = false


func _ready() -> void:
	hurtbox.hit_received.connect(_on_hit_received)
	if not flag_name.is_empty() and GameState.get_flag(flag_name):
		_apply_open_instant()


func _on_hit_received(_hitbox: Hitbox) -> void:
	if _is_activated:
		return
	_is_activated = true
	if not flag_name.is_empty():
		GameState.set_flag(flag_name, true)

	arm.rotation_degrees = 35.0
	tip.color = Color(0.98, 0.85, 0.35, 1.0)
	activated.emit()

	if target_gate != null:
		var tw: Tween = create_tween()
		tw.tween_property(target_gate, "position:y", target_gate.position.y - gate_lift_distance, 0.75).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _apply_open_instant() -> void:
	_is_activated = true
	arm.rotation_degrees = 35.0
	tip.color = Color(0.98, 0.85, 0.35, 1.0)
	if target_gate != null:
		target_gate.position.y -= gate_lift_distance
