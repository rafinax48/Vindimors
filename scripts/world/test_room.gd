extends Node2D
## Controller for the ruins exploration room, wiring NPC dialogue, shortcut gate, and minimalist HUD.

const BATTLE_SCENE_PATH: String = "res://scenes/battle/battle_scene.tscn"

@onready var npc_guard: NpcInteractable = $NpcGreybox
@onready var gate_lever: GateLever = $GateLever
@onready var shortcut_gate: StaticBody2D = $ShortcutGate
@onready var hp_bar: ProgressBar = $HudLayer/TopLeftHud/HBox/VBox/HpBar
@onready var hp_label: Label = $HudLayer/TopLeftHud/HBox/VBox/HpLabel
@onready var essence_label: Label = $HudLayer/TopLeftHud/HBox/VBox/EssenceLabel
@onready var morality_label: Label = $HudLayer/TopLeftHud/HBox/VBox/MoralityLabel


func _ready() -> void:
	GameState.current_room_path = "res://scenes/world/test_room.tscn"
	gate_lever.target_gate = shortcut_gate
	if GameState.get_flag(gate_lever.flag_name):
		gate_lever._apply_open_instant()

	GameState.health_changed.connect(_on_health_changed)
	GameState.morality_changed.connect(_on_morality_changed)
	GameState.essence_changed.connect(_on_essence_changed)

	if GameState.get_flag("guard_killed"):
		npc_guard.queue_free()
	else:
		npc_guard.interaction_completed.connect(_on_npc_interaction_completed)

	_refresh_hud()


func _on_npc_interaction_completed(action: String) -> void:
	if action == "ready_for_battle":
		GameState.set_mode(GameState.Mode.BATTLE)
		get_tree().change_scene_to_file(BATTLE_SCENE_PATH)


func _on_health_changed(_new_hp: int, _max_hp: int) -> void:
	_refresh_hud()


func _on_morality_changed(_revenge: int, _mercy: int) -> void:
	_refresh_hud()


func _on_essence_changed(_new_amount: int) -> void:
	_refresh_hud()


func _refresh_hud() -> void:
	hp_bar.max_value = GameState.max_hp
	hp_bar.value = GameState.current_hp
	hp_label.text = "HP %d/%d" % [GameState.current_hp, GameState.max_hp]
	essence_label.text = "Essence: %d" % GameState.essence

	var guard_status: String = ""
	if GameState.get_flag("guard_killed"):
		guard_status = " | Penjaga: Gugur"
	elif GameState.get_flag("guard_spared"):
		guard_status = " | Penjaga: Diampuni"

	morality_label.text = "Vindicta: %d  |  Mercy: %d%s" % [
		GameState.revenge_points,
		GameState.mercy_points,
		guard_status,
	]
