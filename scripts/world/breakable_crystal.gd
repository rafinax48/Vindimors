class_name BreakableCrystal
extends StaticBody2D
## Destructible glowing crystal that drops Essence and emits shard particles when slashed.

@export var essence_per_hit: int = 5
@export var essence_on_break: int = 15

@onready var health: HealthComponent = $HealthComponent
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var visual: Polygon2D = $Visual
@onready var hit_particles: CPUParticles2D = $HitParticles
@onready var body_collision: CollisionShape2D = $CollisionShape2D

var _broken: bool = false


func _ready() -> void:
	hurtbox.health_component = health
	hurtbox.hit_received.connect(_on_hit_received)
	health.died.connect(_on_died)


func _on_hit_received(_hitbox: Hitbox) -> void:
	if _broken:
		return
	GameState.add_essence(essence_per_hit)
	hit_particles.restart()
	hit_particles.emitting = true
	_flash_hit()


func _on_died() -> void:
	if _broken:
		return
	_broken = true
	GameState.add_essence(essence_on_break)
	visual.visible = false
	body_collision.set_deferred("disabled", true)
	hurtbox.set_deferred("monitoring", false)
	hurtbox.set_deferred("monitorable", false)
	hit_particles.amount = 18
	hit_particles.restart()
	hit_particles.emitting = true
	await get_tree().create_timer(0.55).timeout
	if is_inside_tree():
		queue_free()


func _flash_hit() -> void:
	visual.modulate = Color(2.0, 2.0, 2.0, 1.0)
	await get_tree().create_timer(0.08).timeout
	if not is_inside_tree() or _broken:
		return
	visual.modulate = Color(1.0, 1.0, 1.0, 1.0)
