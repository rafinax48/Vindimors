class_name Player
extends CharacterBody2D
## 2D side-scroller platformer controller with Hollow Knight-inspired directional slash and pogo.

@export var speed: float = 165.0
@export var acceleration: float = 1400.0
@export var friction: float = 1600.0
@export var jump_velocity: float = -335.0
@export var pogo_velocity: float = -290.0
@export var jump_cut_multiplier: float = 0.5
@export var coyote_time: float = 0.1
@export var slash_duration: float = 0.12
@export var slash_cooldown: float = 0.24

@onready var visual_root: Node2D = $VisualRoot
@onready var slash_pivot: Node2D = $SlashPivot
@onready var slash_hitbox: Hitbox = $SlashPivot/SlashHitbox
@onready var slash_arc: Polygon2D = $SlashPivot/SlashArc

var _coyote_timer: float = 0.0
var _facing: float = 1.0
var _slash_cooldown_timer: float = 0.0
var _is_slashing: bool = false
var _is_down_slash: bool = false
var _pogo_used_this_slash: bool = false


func _ready() -> void:
	slash_arc.visible = false
	slash_hitbox.monitoring = false
	slash_hitbox.monitorable = false
	slash_hitbox.damage = GameState.attack_power
	slash_hitbox.area_entered.connect(_on_slash_area_entered)


func _physics_process(delta: float) -> void:
	if _slash_cooldown_timer > 0.0:
		_slash_cooldown_timer = maxf(0.0, _slash_cooldown_timer - delta)

	if not is_on_floor():
		velocity += get_gravity() * delta
		_coyote_timer = maxf(0.0, _coyote_timer - delta)
	else:
		_coyote_timer = coyote_time

	if GameState.current_mode != GameState.Mode.EXPLORATION:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)
		move_and_slide()
		return

	if Input.is_action_just_pressed("jump") and _coyote_timer > 0.0:
		velocity.y = jump_velocity
		_coyote_timer = 0.0

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= jump_cut_multiplier

	var direction: float = Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		_facing = signf(direction)
		visual_root.scale.x = _facing
		velocity.x = move_toward(velocity.x, direction * speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	if Input.is_action_just_pressed("attack") and _slash_cooldown_timer <= 0.0 and not _is_slashing:
		_perform_slash()

	move_and_slide()


func get_facing() -> float:
	return _facing


func _perform_slash() -> void:
	_is_slashing = true
	_slash_cooldown_timer = slash_cooldown
	_pogo_used_this_slash = false
	_is_down_slash = false

	slash_hitbox.damage = GameState.attack_power

	if Input.is_action_pressed("move_up"):
		slash_pivot.rotation = -PI * 0.5
		slash_pivot.scale = Vector2.ONE
	elif Input.is_action_pressed("move_down") and not is_on_floor():
		slash_pivot.rotation = PI * 0.5
		slash_pivot.scale = Vector2.ONE
		_is_down_slash = true
	else:
		slash_pivot.rotation = 0.0
		slash_pivot.scale = Vector2(_facing, 1.0)

	slash_arc.visible = true
	slash_hitbox.monitoring = true
	slash_hitbox.monitorable = true

	await get_tree().create_timer(slash_duration).timeout
	if not is_inside_tree():
		return

	slash_arc.visible = false
	slash_hitbox.monitoring = false
	slash_hitbox.monitorable = false
	_is_slashing = false
	_is_down_slash = false


func _on_slash_area_entered(area: Area2D) -> void:
	if not _is_slashing:
		return
	if area is Hurtbox:
		if _is_down_slash and not _pogo_used_this_slash:
			_pogo_used_this_slash = true
			velocity.y = pogo_velocity
		elif not _is_down_slash and slash_pivot.rotation == 0.0:
			# Subtle Hollow Knight-style recoil when hitting a target horizontally
			velocity.x = -_facing * 75.0
