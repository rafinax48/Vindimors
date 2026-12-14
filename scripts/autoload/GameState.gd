extends Node
## Global singleton managing player stats, revenge/mercy morality,
## story flags, and high-level game flow states for Vindimors.

enum Mode {
	EXPLORATION,
	DIALOGUE,
	BATTLE,
	PAUSED,
	GAME_OVER,
}

signal health_changed(new_hp: int, max_hp: int)
signal mode_changed(new_mode: Mode)
signal morality_changed(revenge_points: int, mercy_points: int)
signal story_flag_changed(flag_name: String, value: bool)
signal essence_changed(new_amount: int)
signal player_died

const DEFAULT_MAX_HP: int = 20
const DEFAULT_ATTACK: int = 5
const DEFAULT_DEFENSE: int = 0

var current_mode: Mode = Mode.EXPLORATION
var max_hp: int = DEFAULT_MAX_HP
var current_hp: int = DEFAULT_MAX_HP
var attack_power: int = DEFAULT_ATTACK
var defense: int = DEFAULT_DEFENSE
var level: int = 1
var xp: int = 0

var revenge_points: int = 0
var mercy_points: int = 0
var essence: int = 0
var story_flags: Dictionary[String, bool] = {}

var current_room_path: String = "res://scenes/world/test_room.tscn"
var spawn_point_name: String = "DefaultSpawn"


func set_mode(new_mode: Mode) -> void:
	if current_mode == new_mode:
		return
	current_mode = new_mode
	mode_changed.emit(current_mode)


func damage_player(amount: int) -> void:
	if amount <= 0 or current_hp <= 0:
		return
	var mitigated: int = maxi(1, amount - defense)
	current_hp = maxi(0, current_hp - mitigated)
	health_changed.emit(current_hp, max_hp)
	if current_hp == 0:
		set_mode(Mode.GAME_OVER)
		player_died.emit()


func heal_player(amount: int) -> void:
	if amount <= 0:
		return
	current_hp = mini(max_hp, current_hp + amount)
	health_changed.emit(current_hp, max_hp)


func add_revenge(amount: int = 1) -> void:
	if amount <= 0:
		return
	revenge_points += amount
	morality_changed.emit(revenge_points, mercy_points)


func add_mercy(amount: int = 1) -> void:
	if amount <= 0:
		return
	mercy_points += amount
	morality_changed.emit(revenge_points, mercy_points)


func add_essence(amount: int = 1) -> void:
	if amount <= 0:
		return
	essence += amount
	essence_changed.emit(essence)


func set_flag(flag_name: String, value: bool = true) -> void:
	story_flags[flag_name] = value
	story_flag_changed.emit(flag_name, value)


func get_flag(flag_name: String) -> bool:
	var val: bool = story_flags.get(flag_name, false)
	return val


func reset_state() -> void:
	max_hp = DEFAULT_MAX_HP
	current_hp = DEFAULT_MAX_HP
	attack_power = DEFAULT_ATTACK
	defense = DEFAULT_DEFENSE
	level = 1
	xp = 0
	revenge_points = 0
	mercy_points = 0
	essence = 0
	story_flags.clear()
	current_room_path = "res://scenes/world/test_room.tscn"
	spawn_point_name = "DefaultSpawn"
	current_mode = Mode.EXPLORATION
	health_changed.emit(current_hp, max_hp)
	morality_changed.emit(revenge_points, mercy_points)
	essence_changed.emit(essence)
	mode_changed.emit(current_mode)
