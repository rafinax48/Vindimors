class_name HealthComponent
extends Node
## Reusable health pool for characters, enemies, and destructibles.

signal health_changed(new_hp: int, max_hp: int)
signal died

@export var max_health: int = 10

var current_health: int = 10


func _ready() -> void:
	current_health = max_health


func take_damage(amount: int) -> void:
	if amount <= 0 or current_health <= 0:
		return
	current_health = maxi(0, current_health - amount)
	health_changed.emit(current_health, max_health)
	if current_health == 0:
		died.emit()


func heal(amount: int) -> void:
	if amount <= 0 or current_health <= 0:
		return
	current_health = mini(max_health, current_health + amount)
	health_changed.emit(current_health, max_health)
