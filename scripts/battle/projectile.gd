class_name BattleProjectile
extends Hitbox
## Simple linear projectile spawned inside the Battle Box during the enemy turn.

var velocity: Vector2 = Vector2.ZERO
var lifetime: float = 4.0

var _age: float = 0.0


func _ready() -> void:
	super._ready()


func _physics_process(delta: float) -> void:
	position += velocity * delta
	_age += delta
	if _age >= lifetime:
		queue_free()
