class_name PrologueInteractable
extends Area2D
## Reusable Area2D interactable with an unshaded prompt label legible in dark scenes.

signal interacted(interact_id: String, node: PrologueInteractable)

@export var interact_id: String = ""
@export var prompt_text: String = "[E] Periksa"
@export var one_shot: bool = false
@export var enabled: bool = true

@onready var prompt_label: Label = $PromptLabel

var _player_in_range: bool = false


func _ready() -> void:
	prompt_label.text = prompt_text
	prompt_label.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or not _player_in_range:
		return
	if GameState.current_mode != GameState.Mode.EXPLORATION:
		return

	if event.is_action_pressed("interact"):
		if one_shot:
			enabled = false
		prompt_label.visible = false
		get_viewport().set_input_as_handled()
		interacted.emit(interact_id, self)


func set_interact_enabled(val: bool) -> void:
	enabled = val
	prompt_label.visible = enabled and _player_in_range and GameState.current_mode == GameState.Mode.EXPLORATION


func set_prompt_text(new_text: String) -> void:
	prompt_text = new_text
	if prompt_label != null:
		prompt_label.text = new_text


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		if enabled and GameState.current_mode == GameState.Mode.EXPLORATION:
			prompt_label.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		prompt_label.visible = false
