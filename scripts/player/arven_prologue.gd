class_name ArvenPrologue
extends CharacterBody2D
## Articulated 2D puppet controller for Arven: multi-joint crutch limp, squash-stretch, and spring-physics lantern/cloak.

const REST_RIG_Y: float = -8.0
const REST_RIG_SCALE: float = 0.28
const REST_TORSO_Y: float = 36.0
const REST_LEFT_LEG_Y: float = 36.0
const REST_STUMP_Y: float = 38.0
const BASE_LIGHT_OFFSET: Vector2 = Vector2(10.0, -4.0)

@export var limp_speed: float = 58.0
@export var crawl_speed: float = 24.0
@export var base_light_energy: float = 1.25

@onready var visual_root: Node2D = $VisualRoot
@onready var step_dust: CPUParticles2D = $VisualRoot/StepDust
@onready var rig_root: Node2D = $VisualRoot/RigRoot
@onready var cloak_pivot: Node2D = $VisualRoot/RigRoot/CloakPivot
@onready var back_arm_pivot: Node2D = $VisualRoot/RigRoot/BackArmPivot
@onready var spear_pivot: Node2D = $VisualRoot/RigRoot/BackArmPivot/SpearPivot
@onready var spear_crutch: Sprite2D = $VisualRoot/RigRoot/BackArmPivot/SpearPivot/SpearCrutch
@onready var left_leg_pivot: Node2D = $VisualRoot/RigRoot/LeftLegPivot
@onready var left_knee_pivot: Node2D = $VisualRoot/RigRoot/LeftLegPivot/LeftKneePivot
@onready var right_stump_pivot: Node2D = $VisualRoot/RigRoot/RightStumpPivot
@onready var torso_pivot: Node2D = $VisualRoot/RigRoot/TorsoPivot
@onready var helmet_pivot: Node2D = $VisualRoot/RigRoot/TorsoPivot/HelmetPivot
@onready var front_arm_pivot: Node2D = $VisualRoot/RigRoot/TorsoPivot/FrontArmPivot
@onready var front_elbow_pivot: Node2D = $VisualRoot/RigRoot/TorsoPivot/FrontArmPivot/FrontElbowPivot
@onready var lantern_pivot: Node2D = $VisualRoot/RigRoot/TorsoPivot/FrontArmPivot/FrontElbowPivot/LanternPivot
@onready var lantern_visual: Sprite2D = $VisualRoot/RigRoot/TorsoPivot/FrontArmPivot/FrontElbowPivot/LanternPivot/LanternVisual
@onready var lantern_light: PointLight2D = $LanternLight
@onready var camera: Camera2D = $Camera2D

var can_move: bool = false
var has_crutch: bool = false
var has_lantern: bool = false

var _facing: float = 1.0
var _limp_phase: float = 0.0
var _crawl_phase: float = 0.0
var _idle_phase: float = 0.0
var _flicker_phase: float = 0.0
var _is_collapsed: bool = false
var _is_standing_up: bool = false
var _dust_armed: bool = false
var _crawl_dust_armed: bool = false
var _prev_vel_x: float = 0.0
var _lantern_angle: float = 0.0
var _lantern_ang_vel: float = 0.0
var _cloak_angle: float = 0.0
var _cloak_ang_vel: float = 0.0
var _lantern_light_extra_offset: Vector2 = Vector2.ZERO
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
	if can_move and not _is_standing_up and GameState.current_mode == GameState.Mode.EXPLORATION:
		dir = Input.get_axis("move_left", "move_right")

	_idle_phase = fposmod(_idle_phase + delta * 2.2, TAU)

	if _is_standing_up:
		velocity.x = 0.0
	elif _is_collapsed:
		if dir != 0.0:
			_facing = signf(dir)
			visual_root.scale.x = _facing
			_crawl_phase = fposmod(_crawl_phase + delta * 5.2, TAU)
			var drag_factor: float = _apply_floor_crawl_pose(delta)
			velocity.x = dir * crawl_speed * drag_factor
		else:
			velocity.x = 0.0
			_apply_collapse_pose(delta)
	elif dir != 0.0:
		_facing = signf(dir)
		visual_root.scale.x = _facing
		var cycle_speed: float = 6.8 if has_crutch else 5.2
		_limp_phase = fposmod(_limp_phase + delta * cycle_speed, TAU)
		var stride_factor: float = _apply_limp_pose(delta)
		var base_speed: float = limp_speed if has_crutch else crawl_speed
		velocity.x = dir * base_speed * stride_factor
	else:
		velocity.x = 0.0
		_apply_idle_pose(delta)

	_update_secondary_springs(delta)
	move_and_slide()

	if has_lantern:
		lantern_light.global_position = lantern_visual.global_position + _lantern_light_extra_offset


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
	if enabled:
		lantern_light.global_position = lantern_visual.global_position + _lantern_light_extra_offset


func set_crutch_equipped(equipped: bool) -> void:
	has_crutch = equipped
	spear_crutch.visible = equipped


func set_collapsed(collapsed: bool) -> void:
	_is_collapsed = collapsed


func play_stand_up_with_crutch() -> void:
	_is_standing_up = true
	set_crutch_equipped(true)

	# Stage 1: Plant the broken spear into the stone floor and brace
	var t_plant: Tween = create_tween().set_parallel(true)
	t_plant.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t_plant.tween_property(back_arm_pivot, "rotation", -0.38, 0.38)
	t_plant.tween_property(spear_pivot, "rotation", 0.32, 0.38)
	t_plant.tween_property(torso_pivot, "rotation", 0.52, 0.38)
	t_plant.tween_property(helmet_pivot, "rotation", 0.32, 0.38)
	step_dust.restart()
	step_dust.emitting = true
	await t_plant.finished
	if not is_inside_tree():
		return

	# Stage 2: Strain halfway up while leaning weight onto the spear
	var t_push: Tween = create_tween().set_parallel(true)
	t_push.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	t_push.tween_property(rig_root, "position:y", -2.0, 0.65)
	t_push.tween_property(rig_root, "scale", Vector2(REST_RIG_SCALE * 1.03, REST_RIG_SCALE * 0.97), 0.32)
	t_push.tween_property(left_leg_pivot, "rotation", -0.24, 0.65)
	t_push.tween_property(left_knee_pivot, "rotation", 0.42, 0.65)
	t_push.tween_property(torso_pivot, "rotation", 0.22, 0.65)
	t_push.tween_property(helmet_pivot, "rotation", 0.14, 0.65)
	t_push.tween_property(back_arm_pivot, "rotation", 0.08, 0.65)
	t_push.tween_property(spear_pivot, "rotation", -0.06, 0.65)
	step_dust.restart()
	step_dust.emitting = true
	await t_push.finished
	if not is_inside_tree():
		return

	# Stage 3: Rise into steady standing posture holding the spear crutch
	var t_rise: Tween = create_tween().set_parallel(true)
	t_rise.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t_rise.tween_property(rig_root, "position:y", REST_RIG_Y, 0.48)
	t_rise.tween_property(rig_root, "scale", Vector2(REST_RIG_SCALE, REST_RIG_SCALE), 0.48)
	t_rise.tween_property(left_leg_pivot, "rotation", 0.0, 0.48)
	t_rise.tween_property(left_knee_pivot, "rotation", 0.04, 0.48)
	t_rise.tween_property(right_stump_pivot, "rotation", 0.0, 0.48)
	t_rise.tween_property(torso_pivot, "rotation", 0.03, 0.48)
	t_rise.tween_property(helmet_pivot, "rotation", 0.0, 0.48)
	t_rise.tween_property(back_arm_pivot, "rotation", 0.0, 0.48)
	t_rise.tween_property(spear_pivot, "rotation", 0.0, 0.48)
	t_rise.tween_property(front_arm_pivot, "rotation", 0.0, 0.48)
	t_rise.tween_property(front_elbow_pivot, "rotation", 0.0, 0.48)
	await t_rise.finished
	if not is_inside_tree():
		return

	_is_collapsed = false
	_is_standing_up = false


func set_lantern_offset(offset: Vector2, duration: float = 0.5) -> void:
	var target_extra: Vector2 = offset - BASE_LIGHT_OFFSET
	var tw: Tween = create_tween()
	tw.tween_property(self, "_lantern_light_extra_offset", target_extra, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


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
	var p: float = _limp_phase
	var push_wave: float = maxf(0.0, sin(p - 0.55))
	var stride_factor: float = 0.35 + 1.25 * pow(push_wave, 1.6)

	# Arm & emit step dust once per cycle as the boot lands heavily after push apex
	if push_wave > 0.65:
		_dust_armed = true
	elif _dust_armed and push_wave < 0.12:
		_dust_armed = false
		step_dust.restart()
		step_dust.emitting = true

	# Continuous harmonic kinematics across every joint
	var lift_wave: float = sin(p - 0.55)
	var impact_wave: float = maxf(0.0, -sin(p - 0.8))
	var target_rig_y: float = REST_RIG_Y - maxf(0.0, lift_wave) * 3.6 + impact_wave * 1.6
	var squash_x: float = REST_RIG_SCALE * (1.0 + impact_wave * 0.05 - maxf(0.0, lift_wave) * 0.03)
	var squash_y: float = REST_RIG_SCALE * (1.0 - impact_wave * 0.06 + maxf(0.0, lift_wave) * 0.04)

	var crutch_amp: float = 1.0 if has_crutch else 0.45
	var target_back_arm_rot: float = (-0.04 - 0.30 * sin(p + 0.4)) * crutch_amp
	var target_spear_rot: float = -target_back_arm_rot * 0.55

	# Two-segment left leg: hip swings forward while knee tucks then extends to plant
	var leg_swing: float = sin(p - 0.45)
	var target_left_leg_rot: float = -0.10 - 0.36 * leg_swing
	var knee_tuck: float = maxf(0.0, sin(p - 0.1))
	var target_left_knee_rot: float = 0.14 + 0.58 * knee_tuck - 0.22 * maxf(0.0, sin(p - 1.3))
	var target_left_leg_y: float = REST_LEFT_LEG_Y - maxf(0.0, leg_swing) * 2.2

	# Severed right stump counter-swings noticeably
	var target_stump_rot: float = 0.04 + 0.20 * sin(p - 0.45)

	# Torso heave & overlapping helmet lag
	var target_torso_rot: float = (0.06 if has_crutch else 0.14) + 0.11 * cos(p)
	var target_torso_y: float = REST_TORSO_Y + sin(p * 2.0) * 1.1
	var target_helmet_rot: float = 0.03 + 0.09 * cos(p - 0.65)

	# Two-segment front arm steadies the lantern ahead
	var target_front_arm_rot: float = -0.02 - 0.16 * sin(p - 0.3)
	var target_front_elbow_rot: float = -0.04 + 0.20 * cos(p - 0.5)

	var blend: float = minf(1.0, 15.0 * delta)
	rig_root.position.y = lerpf(rig_root.position.y, target_rig_y, blend)
	rig_root.scale.x = lerpf(rig_root.scale.x, squash_x, blend)
	rig_root.scale.y = lerpf(rig_root.scale.y, squash_y, blend)
	back_arm_pivot.rotation = lerpf(back_arm_pivot.rotation, target_back_arm_rot, blend)
	spear_pivot.rotation = lerpf(spear_pivot.rotation, target_spear_rot, blend)
	left_leg_pivot.rotation = lerpf(left_leg_pivot.rotation, target_left_leg_rot, blend)
	left_leg_pivot.position.y = lerpf(left_leg_pivot.position.y, target_left_leg_y, blend)
	left_knee_pivot.rotation = lerpf(left_knee_pivot.rotation, target_left_knee_rot, blend)
	right_stump_pivot.rotation = lerpf(right_stump_pivot.rotation, target_stump_rot, blend)
	right_stump_pivot.position.y = lerpf(right_stump_pivot.position.y, REST_STUMP_Y, blend)
	torso_pivot.rotation = lerpf(torso_pivot.rotation, target_torso_rot, blend)
	torso_pivot.position.y = lerpf(torso_pivot.position.y, target_torso_y, blend)
	helmet_pivot.rotation = lerpf(helmet_pivot.rotation, target_helmet_rot, blend)
	front_arm_pivot.rotation = lerpf(front_arm_pivot.rotation, target_front_arm_rot, blend)
	front_elbow_pivot.rotation = lerpf(front_elbow_pivot.rotation, target_front_elbow_rot, blend)

	return stride_factor


func _apply_idle_pose(delta: float) -> void:
	var breath: float = sin(_idle_phase)
	var breath_lag: float = sin(_idle_phase - 0.6)
	var blend: float = minf(1.0, 10.0 * delta)

	rig_root.position.y = lerpf(rig_root.position.y, REST_RIG_Y, blend)
	rig_root.scale.x = lerpf(rig_root.scale.x, REST_RIG_SCALE, blend)
	rig_root.scale.y = lerpf(rig_root.scale.y, REST_RIG_SCALE, blend)
	back_arm_pivot.rotation = lerpf(back_arm_pivot.rotation, breath_lag * 0.02, blend)
	spear_pivot.rotation = lerpf(spear_pivot.rotation, -breath_lag * 0.02, blend)
	left_leg_pivot.rotation = lerpf(left_leg_pivot.rotation, -0.02 + breath * 0.015, blend)
	left_leg_pivot.position.y = lerpf(left_leg_pivot.position.y, REST_LEFT_LEG_Y, blend)
	left_knee_pivot.rotation = lerpf(left_knee_pivot.rotation, 0.04 - breath * 0.025, blend)
	right_stump_pivot.rotation = lerpf(right_stump_pivot.rotation, breath_lag * 0.025, blend)
	right_stump_pivot.position.y = lerpf(right_stump_pivot.position.y, REST_STUMP_Y, blend)
	torso_pivot.rotation = lerpf(torso_pivot.rotation, 0.03 + breath * 0.025, blend)
	torso_pivot.position.y = lerpf(torso_pivot.position.y, REST_TORSO_Y + breath * 1.5, blend)
	helmet_pivot.rotation = lerpf(helmet_pivot.rotation, breath_lag * 0.04, blend)
	front_arm_pivot.rotation = lerpf(front_arm_pivot.rotation, breath * 0.03, blend)
	front_elbow_pivot.rotation = lerpf(front_elbow_pivot.rotation, breath_lag * 0.04, blend)


func _apply_floor_crawl_pose(delta: float) -> float:
	var blend: float = minf(1.0, 12.0 * delta)
	var s: float = sin(_crawl_phase)
	var pull: float = maxf(0.0, s)
	var reach: float = maxf(0.0, -s)
	var drag_factor: float = 0.45 + 0.95 * pow(pull, 1.3)

	# Low dragged torso with labored heave when pulling forward
	rig_root.position.y = lerpf(rig_root.position.y, 2.8 - pull * 1.4, blend)
	rig_root.scale.x = lerpf(rig_root.scale.x, REST_RIG_SCALE * (1.05 - pull * 0.03), blend)
	rig_root.scale.y = lerpf(rig_root.scale.y, REST_RIG_SCALE * (0.95 + pull * 0.03), blend)

	# Reaching arms scrape and pull across the dungeon floor
	back_arm_pivot.rotation = lerpf(back_arm_pivot.rotation, 0.65 - reach * 0.85 + pull * 0.25, blend)
	spear_pivot.rotation = lerpf(spear_pivot.rotation, -0.25, blend)
	front_arm_pivot.rotation = lerpf(front_arm_pivot.rotation, 0.55 - reach * 0.78 + pull * 0.30, blend)
	front_elbow_pivot.rotation = lerpf(front_elbow_pivot.rotation, 0.45 + pull * 0.35 - reach * 0.25, blend)

	# Good leg pushes/drags behind while injured stump trails low
	left_leg_pivot.rotation = lerpf(left_leg_pivot.rotation, -0.78 + pull * 0.34, blend)
	left_leg_pivot.position.y = lerpf(left_leg_pivot.position.y, REST_LEFT_LEG_Y, blend)
	left_knee_pivot.rotation = lerpf(left_knee_pivot.rotation, 1.05 - pull * 0.28, blend)
	right_stump_pivot.rotation = lerpf(right_stump_pivot.rotation, -0.32 + pull * 0.14, blend)

	torso_pivot.rotation = lerpf(torso_pivot.rotation, 0.50 + pull * 0.10, blend)
	torso_pivot.position.y = lerpf(torso_pivot.position.y, REST_TORSO_Y + pull * 1.2, blend)
	helmet_pivot.rotation = lerpf(helmet_pivot.rotation, 0.24 - pull * 0.12, blend)

	if pull > 0.75 and not _crawl_dust_armed:
		_crawl_dust_armed = true
		step_dust.restart()
		step_dust.emitting = true
	elif pull < 0.25:
		_crawl_dust_armed = false

	return drag_factor


func _apply_collapse_pose(delta: float) -> void:
	var blend: float = minf(1.0, 11.0 * delta)
	var pant: float = sin(_idle_phase * 2.1)
	var pant_lag: float = sin(_idle_phase * 2.1 - 0.5)
	rig_root.position.y = lerpf(rig_root.position.y, 2.5 + pant * 0.35, blend)
	rig_root.scale.x = lerpf(rig_root.scale.x, REST_RIG_SCALE * (1.04 - pant * 0.015), blend)
	rig_root.scale.y = lerpf(rig_root.scale.y, REST_RIG_SCALE * (0.96 + pant * 0.015), blend)
	back_arm_pivot.rotation = lerpf(back_arm_pivot.rotation, 0.35 + pant * 0.04, blend)
	spear_pivot.rotation = lerpf(spear_pivot.rotation, -0.25, blend)
	left_leg_pivot.rotation = lerpf(left_leg_pivot.rotation, -0.68, blend)
	left_leg_pivot.position.y = lerpf(left_leg_pivot.position.y, REST_LEFT_LEG_Y, blend)
	left_knee_pivot.rotation = lerpf(left_knee_pivot.rotation, 0.95, blend)
	right_stump_pivot.rotation = lerpf(right_stump_pivot.rotation, -0.22, blend)
	torso_pivot.rotation = lerpf(torso_pivot.rotation, 0.44 + pant * 0.045, blend)
	torso_pivot.position.y = lerpf(torso_pivot.position.y, REST_TORSO_Y + pant * 0.6, blend)
	helmet_pivot.rotation = lerpf(helmet_pivot.rotation, 0.30 + pant_lag * 0.05, blend)
	front_arm_pivot.rotation = lerpf(front_arm_pivot.rotation, 0.25 + pant * 0.04, blend)
	front_elbow_pivot.rotation = lerpf(front_elbow_pivot.rotation, 0.35 + pant_lag * 0.05, blend)


func _update_secondary_springs(delta: float) -> void:
	var dt: float = minf(delta, 0.05)
	var accel_x: float = (velocity.x - _prev_vel_x) / maxf(dt, 0.001)
	_prev_vel_x = velocity.x

	# Lantern damped pendulum (hangs downward + responds to body acceleration & idle breeze)
	var down_comp: float = -(torso_pivot.rotation + front_arm_pivot.rotation + front_elbow_pivot.rotation)
	var target_lantern: float = down_comp + sin(_idle_phase * 0.9) * 0.05
	var lantern_kick: float = clampf(-accel_x * 0.0012 * _facing, -0.45, 0.45)
	var lantern_torque: float = (target_lantern - _lantern_angle) * 42.0 - _lantern_ang_vel * 4.5 + lantern_kick
	_lantern_ang_vel += lantern_torque * dt
	_lantern_angle = clampf(_lantern_angle + _lantern_ang_vel * dt, -0.58, 0.58)
	lantern_pivot.rotation = _lantern_angle

	# Cloak spring-damper (trails behind speed + soft dungeon draft flutter)
	var speed_drag: float = clampf(absf(velocity.x) * 0.0028, 0.0, 0.28)
	var stride_flutter: float = sin(_limp_phase) * (0.08 if absf(velocity.x) > 1.0 else 0.0)
	var target_cloak: float = speed_drag + stride_flutter + sin(_idle_phase * 1.4) * 0.05
	var cloak_torque: float = (target_cloak - _cloak_angle) * 32.0 - _cloak_ang_vel * 5.5
	_cloak_ang_vel += cloak_torque * dt
	_cloak_angle = clampf(_cloak_angle + _cloak_ang_vel * dt, -0.20, 0.45)
	cloak_pivot.rotation = _cloak_angle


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
