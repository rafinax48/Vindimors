class_name BattleSoul
extends CharacterBody2D
## Player's soul inside the Undertale-style dodge arena.

signal hit_taken(damage: int)

@export var move_speed: float = 135.0

@onready var visual: ColorRect = $Visual
@onready var hurtbox: Hurtbox = $Hurtbox

var can_move: bool = false


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	hurtbox.hit_received.connect(_on_hit_received)


func _physics_process(_delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		return

	var input_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_vec * move_speed
	move_and_slide()


func set_active(active: bool) -> void:
	can_move = active
	visible = active
	hurtbox.set_deferred("monitoring", active)


func _on_hit_received(hitbox: Hitbox) -> void:
	if not can_move:
		return
	GameState.damage_player(hitbox.damage)
	hit_taken.emit(hitbox.damage)
	_flash_hit()


func _flash_hit() -> void:
	visual.modulate = Color(1.0, 1.0, 1.0, 0.35)
	await get_tree().create_timer(hurtbox.invincibility_duration).timeout
	if not is_inside_tree():
		return
	visual.modulate = Color(1.0, 1.0, 1.0, 1.0)
