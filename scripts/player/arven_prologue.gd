class_name ArvenPrologue
extends CharacterBody2D
## Playable protagonist for the Prologue: articulated one-legged soldier with a 3-phase crutch limp cycle.

const REST_RIG_Y: float = -8.0
const REST_TORSO_Y: float = 36.0
const REST_LEFT_LEG_Y: float = 38.0
const REST_STUMP_Y: float = 38.0

@export var limp_speed: float = 58.0
@export var crawl_speed: float = 24.0
@export var base_light_energy: float = 1.25

@onready var visual_root: Node2D = $VisualRoot
@onready var step_dust: CPUParticles2D = $VisualRoot/StepDust
@onready var rig_root: Node2D = $VisualRoot/RigRoot
@onready var cloak_pivot: Node2D = $VisualRoot/RigRoot/CloakPivot
@onready var back_arm_pivot: Node2D = $VisualRoot/RigRoot/BackArmPivot
@onready var spear_crutch: Node2D = $VisualRoot/RigRoot/BackArmPivot/SpearCrutch
@onready var left_leg_pivot: Node2D = $VisualRoot/RigRoot/LeftLegPivot
@onready var right_stump_pivot: Node2D = $VisualRoot/RigRoot/RightStumpPivot
@onready var torso_pivot: Node2D = $VisualRoot/RigRoot/TorsoPivot
@onready var helmet_pivot: Node2D = $VisualRoot/RigRoot/TorsoPivot/HelmetPivot
@onready var front_arm_pivot: Node2D = $VisualRoot/RigRoot/TorsoPivot/FrontArmPivot
@onready var lantern_pivot: Node2D = $VisualRoot/RigRoot/TorsoPivot/FrontArmPivot/LanternPivot
@onready var lantern_visual: Sprite2D = $VisualRoot/RigRoot/TorsoPivot/FrontArmPivot/LanternPivot/LanternVisual
@onready var lantern_light: PointLight2D = $LanternLight
@onready var camera: Camera2D = $Camera2D

var can_move: bool = false
var has_crutch: bool = false
var has_lantern: bool = false

var _facing: float = 1.0
var _limp_phase: float = 0.0
var _idle_phase: float = 0.0
var _flicker_phase: float = 0.0
var _is_collapsed: bool = false
var _dust_emitted_this_step: bool = false
var _shake_time: float = 0.0
var _shake_intensity: float = 0.0
var _base_camera_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("player")
	lantern_light.texture = _create_radial_light_texture()
	lantern_light.enabled = false
	lantern_visual.visible = false
	spear_crutch.visible = false


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var dir: float = 0.0
	if can_move and not _is_collapsed and GameState.current_mode == GameState.Mode.EXPLORATION:
		dir = Input.get_axis("move_left", "move_right")

	if _is_collapsed:
		velocity.x = 0.0
		_apply_collapse_pose(delta)
	elif dir != 0.0:
		_facing = signf(dir)
		visual_root.scale.x = _facing
		var cycle_speed: float = 7.2 if has_crutch else 5.6
		_limp_phase = fposmod(_limp_phase + delta * cycle_speed, TAU)
		var stride_factor: float = _apply_limp_pose(delta)
		var base_speed: float = limp_speed if has_crutch else crawl_speed
		velocity.x = dir * base_speed * stride_factor
	else:
		velocity.x = 0.0
		_apply_idle_pose(delta)

	move_and_slide()


func _process(delta: float) -> void:
	if has_lantern:
		_flicker_phase += delta * 6.5
		lantern_light.energy = base_light_energy + sin(_flicker_phase) * 0.05 + sin(_flicker_phase * 2.3) * 0.03

	if _shake_time > 0.0:
		_shake_time = maxf(0.0, _shake_time - delta)
		var shake_vec: Vector2 = Vector2(
			randf_range(-_shake_intensity, _shake_intensity),
			randf_range(-_shake_intensity, _shake_intensity)
		)
		camera.offset = _base_camera_offset + shake_vec
	else:
		camera.offset = _base_camera_offset


func set_lantern_enabled(enabled: bool) -> void:
	has_lantern = enabled
	lantern_light.enabled = enabled
	lantern_visual.visible = enabled


func set_crutch_equipped(equipped: bool) -> void:
	has_crutch = equipped
	spear_crutch.visible = equipped


func set_collapsed(collapsed: bool) -> void:
	_is_collapsed = collapsed


func set_lantern_offset(offset: Vector2, duration: float = 0.5) -> void:
	var tw: Tween = create_tween()
	tw.tween_property(lantern_light, "position", offset, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func shake(intensity: float, duration: float) -> void:
	_shake_intensity = intensity
	_shake_time = duration


func tween_zoom(target_zoom: Vector2, duration: float) -> void:
	var tw: Tween = create_tween()
	tw.tween_property(camera, "zoom", target_zoom, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func tween_camera_offset(target_offset: Vector2, duration: float) -> void:
	var tw: Tween = create_tween()
	tw.tween_property(self, "_base_camera_offset", target_offset, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _apply_limp_pose(delta: float) -> float:
	var t: float = _limp_phase / TAU
	if t < 0.35:
		_dust_emitted_this_step = false

	var stride_factor: float = 1.0
	var target_rig_y: float = REST_RIG_Y
	var target_back_arm_rot: float = 0.0
	var target_left_leg_rot: float = 0.0
	var target_left_leg_y: float = REST_LEFT_LEG_Y
	var target_stump_rot: float = 0.0
	var target_torso_rot: float = 0.0
	var target_helmet_rot: float = 0.0
	var target_cloak_rot: float = 0.0
	var target_front_arm_rot: float = 0.0

	if t < 0.35:
		# Phase 1: Plant broken spear crutch forward, lean weight slightly ahead
		stride_factor = 0.38
		target_rig_y = REST_RIG_Y + 0.4
		target_back_arm_rot = -0.28 if has_crutch else -0.14
		target_left_leg_rot = 0.14
		target_stump_rot = 0.06
		target_torso_rot = 0.11 if has_crutch else 0.18
		target_helmet_rot = 0.07
		target_cloak_rot = 0.10
		target_front_arm_rot = 0.05
	elif t < 0.72:
		# Phase 2: Push off crutch, lift & swing sound left leg forward
		stride_factor = 1.58
		target_rig_y = REST_RIG_Y - 3.2
		target_back_arm_rot = 0.20 if has_crutch else 0.12
		target_left_leg_rot = -0.36
		target_left_leg_y = REST_LEFT_LEG_Y - 2.0
		target_stump_rot = -0.16
		target_torso_rot = -0.02 if has_crutch else 0.08
		target_helmet_rot = -0.03
		target_cloak_rot = 0.24
		target_front_arm_rot = -0.08
	else:
		# Phase 3: Heavy landing & weight settle
		stride_factor = 0.55
		target_rig_y = REST_RIG_Y + 1.2
		target_back_arm_rot = -0.04
		target_left_leg_rot = 0.05
		target_stump_rot = 0.04
		target_torso_rot = 0.06
		target_helmet_rot = 0.04
		target_cloak_rot = 0.08
		target_front_arm_rot = 0.02
		if not _dust_emitted_this_step and t >= 0.74:
			_dust_emitted_this_step = true
			step_dust.restart()
			step_dust.emitting = true

	var blend: float = minf(1.0, 14.0 * delta)
	rig_root.position.y = lerpf(rig_root.position.y, target_rig_y, blend)
	back_arm_pivot.rotation = lerpf(back_arm_pivot.rotation, target_back_arm_rot, blend)
	left_leg_pivot.rotation = lerpf(left_leg_pivot.rotation, target_left_leg_rot, blend)
	left_leg_pivot.position.y = lerpf(left_leg_pivot.position.y, target_left_leg_y, blend)
	right_stump_pivot.rotation = lerpf(right_stump_pivot.rotation, target_stump_rot, blend)
	right_stump_pivot.position.y = lerpf(right_stump_pivot.position.y, REST_STUMP_Y, blend)
	torso_pivot.rotation = lerpf(torso_pivot.rotation, target_torso_rot, blend)
	torso_pivot.position.y = lerpf(torso_pivot.position.y, REST_TORSO_Y, blend)
	helmet_pivot.rotation = lerpf(helmet_pivot.rotation, target_helmet_rot, blend)
	cloak_pivot.rotation = lerpf(cloak_pivot.rotation, target_cloak_rot, blend)
	front_arm_pivot.rotation = lerpf(front_arm_pivot.rotation, target_front_arm_rot, blend)

	var lantern_sway: float = sin(_limp_phase - 0.9) * 0.16
	lantern_pivot.rotation = -(torso_pivot.rotation + front_arm_pivot.rotation) + lantern_sway
	return stride_factor


func _apply_idle_pose(delta: float) -> void:
	_idle_phase = fposmod(_idle_phase + delta * 2.2, TAU)
	var breath: float = sin(_idle_phase)
	var blend: float = minf(1.0, 10.0 * delta)

	rig_root.position.y = lerpf(rig_root.position.y, REST_RIG_Y, blend)
	back_arm_pivot.rotation = lerpf(back_arm_pivot.rotation, 0.0, blend)
	left_leg_pivot.rotation = lerpf(left_leg_pivot.rotation, 0.0, blend)
	left_leg_pivot.position.y = lerpf(left_leg_pivot.position.y, REST_LEFT_LEG_Y, blend)
	right_stump_pivot.rotation = lerpf(right_stump_pivot.rotation, 0.0, blend)
	right_stump_pivot.position.y = lerpf(right_stump_pivot.position.y, REST_STUMP_Y, blend)
	torso_pivot.rotation = lerpf(torso_pivot.rotation, 0.02, blend)
	torso_pivot.position.y = lerpf(torso_pivot.position.y, REST_TORSO_Y + breath * 1.2, blend)
	helmet_pivot.rotation = lerpf(helmet_pivot.rotation, breath * 0.03, blend)
	cloak_pivot.rotation = lerpf(cloak_pivot.rotation, breath * 0.03, blend)
	front_arm_pivot.rotation = lerpf(front_arm_pivot.rotation, breath * 0.02, blend)
	lantern_pivot.rotation = -(torso_pivot.rotation + front_arm_pivot.rotation) + sin(_idle_phase * 0.8) * 0.06


func _apply_collapse_pose(delta: float) -> void:
	var blend: float = minf(1.0, 11.0 * delta)
	rig_root.position.y = lerpf(rig_root.position.y, 1.0, blend)
	back_arm_pivot.rotation = lerpf(back_arm_pivot.rotation, 0.35, blend)
	left_leg_pivot.rotation = lerpf(left_leg_pivot.rotation, -0.45, blend)
	left_leg_pivot.position.y = lerpf(left_leg_pivot.position.y, REST_LEFT_LEG_Y, blend)
	right_stump_pivot.rotation = lerpf(right_stump_pivot.rotation, -0.18, blend)
	torso_pivot.rotation = lerpf(torso_pivot.rotation, 0.42, blend)
	torso_pivot.position.y = lerpf(torso_pivot.position.y, REST_TORSO_Y, blend)
	helmet_pivot.rotation = lerpf(helmet_pivot.rotation, 0.28, blend)
	cloak_pivot.rotation = lerpf(cloak_pivot.rotation, 0.25, blend)
	front_arm_pivot.rotation = lerpf(front_arm_pivot.rotation, 0.35, blend)
	lantern_pivot.rotation = -(torso_pivot.rotation + front_arm_pivot.rotation)


func _create_radial_light_texture() -> GradientTexture2D:
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	grad.set_color(1, Color(0.0, 0.0, 0.0, 0.0))
	grad.add_point(0.45, Color(0.85, 0.85, 0.85, 0.65))

	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.gradient = grad
	return tex
