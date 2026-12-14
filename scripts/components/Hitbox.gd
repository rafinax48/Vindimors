class_name Hitbox
extends Area2D
## Marks an area that deals damage to overlapping Hurtbox nodes.

@export var damage: int = 1
@export var knockback_force: float = 0.0


func _ready() -> void:
	monitoring = false
	monitorable = true
