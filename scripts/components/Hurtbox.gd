class_name Hurtbox
extends Area2D
## Detects overlapping Hitbox nodes and forwards damage to a HealthComponent.

signal hit_received(hitbox: Hitbox)

@export var health_component: HealthComponent
@export var invincibility_duration: float = 0.0

var _is_invincible: bool = false


func _ready() -> void:
	monitoring = true
	monitorable = true
	area_entered.connect(_on_area_entered)


func _on_area_entered(area: Area2D) -> void:
	if _is_invincible or not (area is Hitbox):
		return

	var hitbox: Hitbox = area as Hitbox
	hit_received.emit(hitbox)

	if health_component != null:
		health_component.take_damage(hitbox.damage)

	if invincibility_duration > 0.0:
		_start_invincibility()


func _start_invincibility() -> void:
	_is_invincible = true
	await get_tree().create_timer(invincibility_duration).timeout
	if not is_inside_tree():
		return
	_is_invincible = false
