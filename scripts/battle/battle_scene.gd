class_name BattleScene
extends Node2D
## Undertale-inspired turn-based + bullet-dodge battle scene for Vindimors.

enum Phase {
	PLAYER_TURN,
	RESOLVING,
	ENEMY_TURN,
	ENDED,
}

const PROJECTILE_SCENE: PackedScene = preload("res://scenes/battle/projectile.tscn")
const ARENA_CENTER: Vector2 = Vector2(320.0, 190.0)
const ARENA_HALF_SIZE: Vector2 = Vector2(114.0, 52.0)

@export var enemy_name: String = "Penjaga Reruntuhan"
@export var enemy_max_hp: int = 30
@export var acts_to_spare: int = 2
@export var enemy_turn_duration: float = 4.0

@onready var enemy_name_label: Label = %EnemyNameLabel
@onready var enemy_hp_bar: ProgressBar = %EnemyHPBar
@onready var enemy_visual: ColorRect = %EnemyVisual
@onready var narration_label: Label = %NarrationLabel
@onready var status_label: Label = %StatusLabel
@onready var fight_button: Button = %FightButton
@onready var act_button: Button = %ActButton
@onready var item_button: Button = %ItemButton
@onready var mercy_button: Button = %MercyButton
@onready var soul: BattleSoul = $Arena/Soul
@onready var projectiles_node: Node2D = $Arena/Projectiles

var _phase: Phase = Phase.PLAYER_TURN
var _enemy_hp: int = 30
var _act_count: int = 0
var _elixir_count: int = 2
var _is_defeat: bool = false


func _ready() -> void:
	GameState.set_mode(GameState.Mode.BATTLE)
	_enemy_hp = enemy_max_hp

	fight_button.pressed.connect(_on_fight_pressed)
	act_button.pressed.connect(_on_act_pressed)
	item_button.pressed.connect(_on_item_pressed)
	mercy_button.pressed.connect(_on_mercy_pressed)

	GameState.health_changed.connect(_on_player_health_changed)
	GameState.player_died.connect(_on_player_died)

	soul.set_active(false)
	_update_ui()
	_enter_player_turn("Penjaga Reruntuhan menghalangi jalanmu. Pilih aksimu.")


func _unhandled_input(event: InputEvent) -> void:
	if _phase != Phase.ENDED:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_return_to_world()


func _enter_player_turn(message: String) -> void:
	_phase = Phase.PLAYER_TURN
	_clear_projectiles()
	soul.set_active(false)
	narration_label.visible = true
	narration_label.text = message
	_set_buttons_enabled(true)
	_update_ui()
	fight_button.grab_focus()


func _on_fight_pressed() -> void:
	if _phase != Phase.PLAYER_TURN:
		return
	_phase = Phase.RESOLVING
	_set_buttons_enabled(false)

	var bonus: int = GameState.revenge_points
	var dmg: int = GameState.attack_power + bonus
	_enemy_hp = maxi(0, _enemy_hp - dmg)
	_update_ui()
	_flash_enemy()

	if _enemy_hp <= 0:
		GameState.add_revenge(2)
		GameState.set_flag("guard_killed", true)
		_end_battle("Penjaga Reruntuhan tumbang. Dendammu bertambah.\n[E / Enter] Kembali ke reruntuhan.", false)
		return

	narration_label.text = "Kau menebas %s sebesar %d DMG!" % [enemy_name, dmg]
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree() or _phase == Phase.ENDED:
		return
	_start_enemy_turn()


func _on_act_pressed() -> void:
	if _phase != Phase.PLAYER_TURN:
		return
	_phase = Phase.RESOLVING
	_set_buttons_enabled(false)

	_act_count += 1
	_update_ui()

	if _is_spareable():
		narration_label.text = "Kau berbicara dengan tenang. %s menurunkan pedangnya — ia kini bisa diampuni (MERCY)!" % enemy_name
	else:
		narration_label.text = "Kau menatap mata %s dan mencoba memahami penderitaannya (%d/%d)." % [enemy_name, _act_count, acts_to_spare]

	await get_tree().create_timer(1.2).timeout
	if not is_inside_tree() or _phase == Phase.ENDED:
		return
	_start_enemy_turn()


func _on_item_pressed() -> void:
	if _phase != Phase.PLAYER_TURN:
		return
	_phase = Phase.RESOLVING
	_set_buttons_enabled(false)

	if _elixir_count > 0:
		_elixir_count -= 1
		GameState.heal_player(8)
		_update_ui()
		narration_label.text = "Kau meminum Elixir Abu. HP pulih +8! (Sisa: %d)" % _elixir_count
	else:
		narration_label.text = "Tasmu kosong! Tidak ada Elixir tersisa."

	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree() or _phase == Phase.ENDED:
		return
	_start_enemy_turn()


func _on_mercy_pressed() -> void:
	if _phase != Phase.PLAYER_TURN:
		return
	_phase = Phase.RESOLVING
	_set_buttons_enabled(false)

	if _is_spareable():
		GameState.add_mercy(2)
		GameState.set_flag("guard_spared", true)
		_end_battle("Kau mengampuni %s. Ia menunduk dan membuka jalan.\n[E / Enter] Kembali ke reruntuhan." % enemy_name, false)
		return

	narration_label.text = "%s belum mau menyerah. Gunakan ACT untuk meluluhkan hatinya." % enemy_name
	await get_tree().create_timer(1.1).timeout
	if not is_inside_tree() or _phase == Phase.ENDED:
		return
	_start_enemy_turn()


func _start_enemy_turn() -> void:
	_phase = Phase.ENEMY_TURN
	narration_label.visible = false
	soul.position = ARENA_CENTER
	soul.set_active(true)

	var elapsed: float = 0.0
	var spawn_interval: float = 0.42
	while elapsed < enemy_turn_duration:
		if not is_inside_tree() or _phase != Phase.ENEMY_TURN:
			return
		_spawn_projectile()
		await get_tree().create_timer(spawn_interval).timeout
		elapsed += spawn_interval

	if not is_inside_tree() or _phase != Phase.ENEMY_TURN:
		return

	_enter_player_turn("Serangan mereda. Apa langkahmu selanjutnya?")


func _spawn_projectile() -> void:
	var proj: BattleProjectile = PROJECTILE_SCENE.instantiate() as BattleProjectile
	var from_left: bool = randi() % 2 == 0
	var spawn_x: float = ARENA_CENTER.x - ARENA_HALF_SIZE.x if from_left else ARENA_CENTER.x + ARENA_HALF_SIZE.x
	var spawn_y: float = randf_range(ARENA_CENTER.y - ARENA_HALF_SIZE.y + 8.0, ARENA_CENTER.y + ARENA_HALF_SIZE.y - 8.0)
	proj.position = Vector2(spawn_x, spawn_y)

	var dir_to_soul: Vector2 = (soul.position - proj.position).normalized()
	var speed: float = randf_range(95.0, 130.0)
	proj.velocity = dir_to_soul * speed
	proj.lifetime = 3.2
	projectiles_node.add_child(proj)


func _clear_projectiles() -> void:
	for child: Node in projectiles_node.get_children():
		child.queue_free()


func _is_spareable() -> bool:
	return _act_count >= acts_to_spare or _enemy_hp <= int(enemy_max_hp * 0.25)


func _flash_enemy() -> void:
	enemy_visual.modulate = Color(1.0, 0.3, 0.3, 1.0)
	await get_tree().create_timer(0.18).timeout
	if not is_inside_tree():
		return
	enemy_visual.modulate = Color(1.0, 1.0, 1.0, 1.0)


func _on_player_health_changed(_new_hp: int, _max_hp: int) -> void:
	_update_ui()


func _on_player_died() -> void:
	if _phase == Phase.ENDED:
		return
	_end_battle("Jiwamu hancur di dalam kegelapan...\n[E / Enter] Bangkit kembali di reruntuhan.", true)


func _end_battle(message: String, defeated: bool) -> void:
	_phase = Phase.ENDED
	_is_defeat = defeated
	_clear_projectiles()
	soul.set_active(false)
	_set_buttons_enabled(false)
	narration_label.visible = true
	narration_label.text = message
	_update_ui()


func _return_to_world() -> void:
	if _is_defeat:
		GameState.heal_player(GameState.max_hp)
	GameState.set_mode(GameState.Mode.EXPLORATION)
	get_tree().change_scene_to_file(GameState.current_room_path)


func _set_buttons_enabled(enabled: bool) -> void:
	fight_button.disabled = not enabled
	act_button.disabled = not enabled
	item_button.disabled = not enabled
	mercy_button.disabled = not enabled


func _update_ui() -> void:
	enemy_hp_bar.max_value = enemy_max_hp
	enemy_hp_bar.value = _enemy_hp
	if _is_spareable():
		enemy_name_label.text = "%s (Bisa Diampuni)" % enemy_name
		enemy_name_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3, 1.0))
	else:
		enemy_name_label.text = enemy_name
		enemy_name_label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.96, 1.0))

	status_label.text = "HP: %d/%d  |  Elixir: %d  |  Revenge: %d  |  Mercy: %d" % [
		GameState.current_hp,
		GameState.max_hp,
		_elixir_count,
		GameState.revenge_points,
		GameState.mercy_points,
	]
