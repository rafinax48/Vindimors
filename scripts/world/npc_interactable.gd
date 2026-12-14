class_name NpcInteractable
extends Area2D
## Interactable NPC trigger that opens the DialogueBox when the player presses interact.

signal interaction_completed(action: String)

@export_file("*.json") var dialogue_file: String = "res://assets/dialogue/guard_intro.json"
@export var prompt_text: String = "[E] Bicara"

@onready var prompt_label: Label = $PromptLabel

var _player_in_range: bool = false


func _ready() -> void:
	prompt_label.text = prompt_text
	prompt_label.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if not _player_in_range:
		return
	if GameState.current_mode != GameState.Mode.EXPLORATION:
		return

	if event.is_action_pressed("interact"):
		_trigger_dialogue()
		get_viewport().set_input_as_handled()


func _trigger_dialogue() -> void:
	var dialogue_box: DialogueBox = get_tree().get_first_node_in_group("dialogue_box") as DialogueBox
	if dialogue_box == null:
		push_warning("NpcInteractable: No DialogueBox found in group 'dialogue_box'.")
		return
	prompt_label.visible = false
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished, CONNECT_ONE_SHOT)
	dialogue_box.start_from_file(dialogue_file)


func _on_dialogue_finished(action: String) -> void:
	if _player_in_range:
		prompt_label.visible = true
	interaction_completed.emit(action)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = true
		if GameState.current_mode == GameState.Mode.EXPLORATION:
			prompt_label.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		_player_in_range = false
		prompt_label.visible = false
