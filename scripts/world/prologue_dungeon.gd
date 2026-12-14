class_name PrologueDungeon
extends Node2D
## Scripted playable Prologue (Scenes 1-10 + Mini Quest "Permintaan Terakhir") starring Arven.

const NEXT_SCENE_PATH: String = "res://scenes/world/test_room.tscn"

@onready var darkness_modulate: CanvasModulate = $DarknessModulate
@onready var arven: ArvenPrologue = $ArvenPrologue
@onready var dialogue_box: DialogueBox = $DialogueBox

@onready var cell_blocker_col: CollisionShape2D = $Blockers/CellBlocker/CollisionShape2D
@onready var corridor_blocker_col: CollisionShape2D = $Blockers/CorridorBlocker/CollisionShape2D
@onready var throne_blocker_col: CollisionShape2D = $Blockers/ThroneRoomBlocker/CollisionShape2D

@onready var lantern_pickup: PrologueInteractable = $Interactables/LanternPickup
@onready var lantern_pickup_visual: Node2D = $Props/LanternFloorProp
@onready var cell_ambient_light: PointLight2D = $Props/CellAmbientLight
@onready var lantern_floor_light: PointLight2D = $Props/LanternFloorProp/LanternFloorLight
@onready var leg_collapse_trigger: Area2D = $Triggers/LegCollapseTrigger
@onready var spear_pickup: PrologueInteractable = $Interactables/SpearPickup
@onready var spear_pickup_visual: Node2D = $Props/SpearFloorProp

@onready var moan_trigger: Area2D = $Triggers/MoanTrigger
@onready var servant_interact: PrologueInteractable = $Interactables/ServantInteract
@onready var pillar_block: ColorRect = $Props/ServantGroup/PillarBlock
@onready var servant_arm: Node2D = $Props/ServantGroup/ArmPivot
@onready var locket_open_visual: ColorRect = $Props/ServantGroup/LocketOpenVisual

@onready var search_table: PrologueInteractable = $Interactables/SearchTable
@onready var search_blood: PrologueInteractable = $Interactables/SearchBlood
@onready var search_cell: PrologueInteractable = $Interactables/SearchCell

@onready var corridor_reminder_trigger: Area2D = $Triggers/CorridorReminderTrigger
@onready var corridor_trigger: Area2D = $Triggers/CorridorTrigger
@onready var corpse_inspect: PrologueInteractable = $Interactables/CorpseInspect
@onready var throne_door_interact: PrologueInteractable = $Interactables/ThroneDoorInteract
@onready var throne_door_panel: ColorRect = $Props/ThroneDoorVisual

@onready var throne_moonlight: PointLight2D = $Props/ThroneRoom/ThroneMoonlight
@onready var nyx_visual: Node2D = $Props/ThroneRoom/NyxNode
@onready var nyx_eyes: Node2D = $Props/ThroneRoom/NyxNode/EyesGlow
@onready var nyx_smile: ColorRect = $Props/ThroneRoom/NyxNode/WideSmile

@onready var fade_rect: ColorRect = $OverlayUI/FadeRect
@onready var ambient_cue_label: Label = $OverlayUI/AmbientCueLabel
@onready var objective_label: Label = $OverlayUI/ObjectiveLabel
@onready var title_card: Control = $OverlayUI/TitleCard
@onready var title_prompt_label: Label = $OverlayUI/TitleCard/Center/VBox/ContinuePrompt

var _leg_collapsed_done: bool = false
var _moan_heard: bool = false
var _corridor_entered: bool = false
var _title_ready_to_continue: bool = false
var _checked_spots: Dictionary[String, bool] = {}
var _cue_serial: int = 0
var _floor_lantern_pulse: float = 0.0


func _ready() -> void:
	GameState.reset_state()
	GameState.set_mode(GameState.Mode.EXPLORATION)

	darkness_modulate.color = Color(0.11, 0.11, 0.16, 1.0)
	fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	title_card.visible = false
	title_card.modulate.a = 0.0
	ambient_cue_label.text = ""
	objective_label.text = ""

	var soft_light: GradientTexture2D = _create_soft_light_texture()
	throne_moonlight.texture = soft_light
	throne_moonlight.enabled = false
	cell_ambient_light.texture = soft_light
	cell_ambient_light.enabled = true
	lantern_floor_light.texture = soft_light
	lantern_floor_light.enabled = true
	nyx_eyes.visible = false
	nyx_smile.visible = false
	locket_open_visual.visible = false

	arven.can_move = false
	lantern_pickup.set_interact_enabled(false)
	spear_pickup.set_interact_enabled(false)
	servant_interact.set_interact_enabled(false)
	search_table.set_interact_enabled(false)
	search_blood.set_interact_enabled(false)
	search_cell.set_interact_enabled(false)
	corpse_inspect.set_interact_enabled(false)
	throne_door_interact.set_interact_enabled(false)

	lantern_pickup.interacted.connect(_on_interactable_triggered)
	spear_pickup.interacted.connect(_on_interactable_triggered)
	servant_interact.interacted.connect(_on_interactable_triggered)
	search_table.interacted.connect(_on_interactable_triggered)
	search_blood.interacted.connect(_on_interactable_triggered)
	search_cell.interacted.connect(_on_interactable_triggered)
	corpse_inspect.interacted.connect(_on_interactable_triggered)
	throne_door_interact.interacted.connect(_on_interactable_triggered)

	leg_collapse_trigger.body_entered.connect(_on_leg_collapse_entered)
	moan_trigger.body_entered.connect(_on_moan_entered)
	corridor_reminder_trigger.body_entered.connect(_on_corridor_reminder_entered)
	corridor_trigger.body_entered.connect(_on_corridor_entered)

	dialogue_box.dialogue_started.connect(_on_dialogue_started)
	dialogue_box.dialogue_finished.connect(_on_dialogue_finished)

	_run_opening_sequence()


func _process(delta: float) -> void:
	if lantern_floor_light.enabled:
		_floor_lantern_pulse += delta * 4.2
		lantern_floor_light.energy = 0.95 + sin(_floor_lantern_pulse) * 0.12


func _unhandled_input(event: InputEvent) -> void:
	if not _title_ready_to_continue:
		return
	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		_title_ready_to_continue = false
		get_viewport().set_input_as_handled()
		var tw: Tween = create_tween()
		tw.tween_property(title_card, "modulate:a", 0.0, 0.7)
		await tw.finished
		if is_inside_tree():
			GameState.set_mode(GameState.Mode.EXPLORATION)
			get_tree().change_scene_to_file(NEXT_SCENE_PATH)


func _run_opening_sequence() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return

	# Scene 1: Arven wakes in darkness
	_show_cue("[Tetesan air di batu dingin...]", 3.5)
	var fade_tw: Tween = create_tween()
	fade_tw.tween_property(fade_rect, "color:a", 0.0, 1.4)
	await fade_tw.finished
	if not is_inside_tree():
		return

	await _say([
		{"speaker": "Arven", "text": "Ini... penjara? Kenapa aku di sini?"},
	])
	if not is_inside_tree():
		return

	# Scene 2: Pitch dark, looking for lantern
	_show_cue("[Napas berat...]", 3.0)
	await _say([
		{"speaker": "Arven", "text": "Aku butuh cahaya."},
	])
	if not is_inside_tree():
		return

	arven.can_move = true
	lantern_pickup.set_interact_enabled(true)
	_set_objective("Meraba dalam gelap — cari sumber cahaya")


func _on_interactable_triggered(interact_id: String, _node: PrologueInteractable) -> void:
	match interact_id:
		"lantern":
			_play_scene_3_lantern_lit()
		"spear":
			_play_scene_5_take_spear()
		"servant":
			_handle_servant_interaction()
		"search_table":
			_handle_search_spot("table", "Meja terbalik... hanya kayu pecah. Bukan di sini.")
		"search_blood":
			_handle_search_spot("blood", "Genangan darah yang masih hangat... Pasti di sekitar sini.")
		"search_cell":
			_handle_search_cell()
		"corpse_inspect":
			_play_optional_corpse_inspect()
		"throne_door":
			_play_scenes_8_to_10_throne()


func _play_scene_3_lantern_lit() -> void:
	arven.can_move = false
	lantern_pickup_visual.visible = false
	lantern_floor_light.enabled = false
	arven.set_lantern_enabled(true)

	var mod_tw: Tween = create_tween().set_parallel(true)
	mod_tw.tween_property(darkness_modulate, "color", Color(0.07, 0.06, 0.09, 1.0), 0.7)
	mod_tw.tween_property(cell_ambient_light, "energy", 0.0, 0.7)
	_show_cue("[Dentingan musik menusuk... lalu hening]", 3.8)
	await mod_tw.finished
	if not is_inside_tree():
		return

	await _say([
		{"speaker": "Arven", "text": "Tidak... kalian semua..."},
	])
	if not is_inside_tree():
		return

	arven.can_move = true
	_set_objective("Bergerak keluar dari sel")


func _on_leg_collapse_entered(body: Node2D) -> void:
	if _leg_collapsed_done or not body.is_in_group("player"):
		return
	if not arven.has_lantern:
		return

	_leg_collapsed_done = true
	arven.can_move = false
	arven.set_collapsed(true)
	arven.shake(6.5, 0.4)

	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree():
		return

	await _say([
		{"speaker": "Arven", "text": "Kakiku...!"},
	])
	if not is_inside_tree():
		return

	spear_pickup.set_interact_enabled(true)
	arven.can_move = true
	_set_objective("Ngesot ke tombak patah di depanmu")


func _play_scene_5_take_spear() -> void:
	arven.can_move = false
	spear_pickup_visual.visible = false
	cell_blocker_col.set_deferred("disabled", true)
	_show_cue("[Arven menancapkan tombak patah dan memaksa dirinya berdiri...]", 2.8)

	await arven.play_stand_up_with_crutch()
	if not is_inside_tree():
		return

	_show_cue("[Ketukan tombak patah di lantai batu...]", 3.2)

	await get_tree().create_timer(0.3).timeout
	if not is_inside_tree():
		return

	await _say([
		{"speaker": "Arven", "text": "Aku harus keluar."},
	])
	if not is_inside_tree():
		return

	servant_interact.set_interact_enabled(true)
	arven.can_move = true
	_set_objective("Susuri lorong bawah tanah")


func _on_moan_entered(body: Node2D) -> void:
	if _moan_heard or not body.is_in_group("player"):
		return
	_moan_heard = true
	_show_cue("[Terdengar rintihan lirih dari balik reruntuhan...]", 4.0)


func _handle_servant_interaction() -> void:
	if GameState.get_flag("quest_liontin_done"):
		return

	if not GameState.get_flag("quest_liontin_started"):
		GameState.set_flag("quest_liontin_started", true)
		arven.can_move = false
		await _say([
			{"speaker": "Pelayan Istana", "text": "Tolong... liontinku... aku tidak bisa melihatnya..."},
			{"speaker": "Arven", "text": "Bertahanlah, akan kucarikan."},
		])
		if not is_inside_tree():
			return

		search_table.set_interact_enabled(true)
		search_blood.set_interact_enabled(true)
		search_cell.set_interact_enabled(true)
		servant_interact.set_prompt_text("[E] Bicara dengan Pelayan")
		arven.can_move = true
		_set_objective("Cari liontin pelayan dengan lentera (0/3 titik)")
		return

	if not GameState.get_flag("liontin_found"):
		arven.can_move = false
		await _say([
			{"speaker": "Pelayan Istana", "text": "Kumohon... liontin perakku jatuh ke arah lorong sel..."},
		])
		if is_inside_tree():
			arven.can_move = true
		return

	# Stage 3-5: Hand over locket -> Reveal half-body horror
	_play_servant_reveal_sequence()


func _handle_search_spot(spot_key: String, line: String) -> void:
	_checked_spots[spot_key] = true
	arven.can_move = false
	await _say([
		{"speaker": "Arven", "text": line},
	])
	if not is_inside_tree():
		return
	arven.can_move = true
	if not GameState.get_flag("liontin_found"):
		_set_objective("Cari liontin pelayan (%d/3 titik)" % _checked_spots.size())


func _handle_search_cell() -> void:
	_checked_spots["cell"] = true
	GameState.set_flag("liontin_found", true)
	arven.can_move = false
	await _say([
		{"speaker": "Arven", "text": "Di balik jeruji sel yang jebol ini... Itu dia, liontinnya!"},
	])
	if not is_inside_tree():
		return

	servant_interact.set_prompt_text("[E] Serahkan Liontin")
	arven.can_move = true
	_set_objective("Kembali dan serahkan liontin ke pelayan")


func _play_servant_reveal_sequence() -> void:
	GameState.set_flag("quest_liontin_done", true)
	servant_interact.set_interact_enabled(false)
	search_table.set_interact_enabled(false)
	search_blood.set_interact_enabled(false)
	search_cell.set_interact_enabled(false)

	arven.can_move = false
	AudioManager.stop_music(0.4)

	await _say([
		{"speaker": "Pelayan Istana", "text": "Terima kasih... sekarang aku bisa... melihatnya lagi..."},
	])
	if not is_inside_tree():
		return

	# Stage 4: Pillar shifts aside, lantern lowers, camera zooms in slowly, music off
	var pillar_tw: Tween = create_tween().set_parallel(true)
	pillar_tw.tween_property(pillar_block, "position:x", pillar_block.position.x - 36.0, 1.4).set_trans(Tween.TRANS_SINE)
	pillar_tw.tween_property(pillar_block, "rotation_degrees", -18.0, 1.4)
	arven.set_lantern_offset(Vector2(28.0, 18.0), 1.4)
	arven.tween_zoom(Vector2(1.38, 1.38), 1.6)
	_show_cue("[...]", 2.0)

	await pillar_tw.finished
	await get_tree().create_timer(0.35).timeout
	if not is_inside_tree():
		return

	await _say([
		{"speaker": "Pelayan Istana", "text": "Jangan ke atas... yang kecil itu... dia lapar..."},
	])
	if not is_inside_tree():
		return

	# Stage 5: Silence, arm drops, locket opens
	var arm_tw: Tween = create_tween()
	arm_tw.tween_property(servant_arm, "rotation_degrees", 42.0, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await arm_tw.finished
	if not is_inside_tree():
		return

	locket_open_visual.visible = true
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return

	await _say([
		{"speaker": "Arven", "text": "Yang kecil...?"},
	])
	if not is_inside_tree():
		return

	arven.tween_zoom(Vector2.ONE, 0.9)
	arven.set_lantern_offset(Vector2(10.0, -4.0), 0.9)
	corridor_blocker_col.set_deferred("disabled", true)
	corpse_inspect.set_interact_enabled(true)
	throne_door_interact.set_interact_enabled(true)

	await get_tree().create_timer(0.6).timeout
	if is_inside_tree():
		arven.can_move = true
		_set_objective("Teruskan langkah menuju tangga Ruang Takhta")


func _on_corridor_reminder_entered(body: Node2D) -> void:
	if GameState.get_flag("quest_liontin_done") or not body.is_in_group("player"):
		return
	arven.can_move = false
	await _say([
		{"speaker": "Arven", "text": "Rintihan di belakang tadi... aku tidak bisa meninggalkannya begitu saja."},
	])
	if is_inside_tree():
		arven.can_move = true


func _on_corridor_entered(body: Node2D) -> void:
	if _corridor_entered or not body.is_in_group("player"):
		return
	_corridor_entered = true
	arven.can_move = false
	_show_cue("[Samar-samar terdengar suara kunyahan dari atas tangga...]", 4.5)

	await _say([
		{"speaker": "Arven", "text": "Raja... aku harus memperingatkan Raja."},
	])
	if is_inside_tree():
		arven.can_move = true


func _play_optional_corpse_inspect() -> void:
	arven.can_move = false
	await _say([
		{"speaker": "Arven", "text": "Bekas cakaran di dinding batu... Tidak mungkin ini perbuatan prajurit biasa."},
	])
	if is_inside_tree():
		arven.can_move = true


func _play_scenes_8_to_10_throne() -> void:
	arven.can_move = false
	corpse_inspect.set_interact_enabled(false)
	_set_objective("")
	_show_cue("[Suara kunyahan terdengar makin jelas di balik pintu...]", 3.6)

	# Scene 8: Push open the giant throne door
	var door_tw: Tween = create_tween()
	door_tw.tween_property(throne_door_panel, "position:y", throne_door_panel.position.y - 76.0, 1.0).set_trans(Tween.TRANS_SINE)
	throne_blocker_col.set_deferred("disabled", true)

	await _say([
		{"speaker": "Arven", "text": "Yang Mulia...?"},
	])
	if not is_inside_tree():
		return

	# Walk Arven slowly into the throne room and pan camera toward the dais
	throne_moonlight.enabled = true
	var enter_tw: Tween = create_tween().set_parallel(true)
	enter_tw.tween_property(arven, "position:x", 1915.0, 1.4).set_trans(Tween.TRANS_SINE)
	arven.tween_camera_offset(Vector2(145.0, -8.0), 1.5)
	await enter_tw.finished
	if not is_inside_tree():
		return

	# Scene 9: Chewing stops
	_show_cue("[Suara kunyahan berhenti.]", 2.5)
	await get_tree().create_timer(1.0).timeout
	if not is_inside_tree():
		return

	await _say([
		{"speaker": "Arven", "text": "...Nyx?"},
	])
	if not is_inside_tree():
		return

	# Scene 10: Nyx turns, glowing eyes & wide smile appear, Arven tries to back away, lunge!
	nyx_visual.scale.x = -1.0
	nyx_eyes.visible = true
	nyx_smile.visible = true

	var stumble_tw: Tween = create_tween()
	stumble_tw.tween_property(arven, "position:x", arven.position.x - 18.0, 0.35)
	await _say([
		{"speaker": "Arven", "text": "Tunggu, jang—"},
	])
	if not is_inside_tree():
		return

	var lunge_tw: Tween = create_tween()
	lunge_tw.tween_property(nyx_visual, "position:x", arven.position.x + 14.0, 0.22).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	await lunge_tw.finished
	if not is_inside_tree():
		return

	arven.shake(12.0, 0.35)
	arven.set_lantern_enabled(false)
	_show_cue("[Lentera jatuh dan padam.]", 1.8)
	fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)

	await get_tree().create_timer(1.5).timeout
	if not is_inside_tree():
		return

	# Title card: VINDIMORS
	title_card.visible = true
	title_prompt_label.visible = false
	var title_tw: Tween = create_tween()
	title_tw.tween_property(title_card, "modulate:a", 1.0, 1.6)
	await title_tw.finished
	if not is_inside_tree():
		return

	title_prompt_label.visible = true
	_title_ready_to_continue = true


func _say(lines: Array[Dictionary]) -> void:
	dialogue_box.start_lines(lines)
	await dialogue_box.dialogue_finished
	await get_tree().process_frame


func _show_cue(text: String, duration: float = 3.0) -> void:
	_cue_serial += 1
	var my_serial: int = _cue_serial
	ambient_cue_label.text = text
	ambient_cue_label.modulate.a = 1.0
	await get_tree().create_timer(duration).timeout
	if not is_inside_tree() or my_serial != _cue_serial:
		return
	var tw: Tween = create_tween()
	tw.tween_property(ambient_cue_label, "modulate:a", 0.0, 0.6)


func _set_objective(text: String) -> void:
	objective_label.text = text


func _on_dialogue_started() -> void:
	objective_label.visible = false


func _on_dialogue_finished(_action: String) -> void:
	if not title_card.visible:
		objective_label.visible = true


func _create_soft_light_texture() -> GradientTexture2D:
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	grad.set_color(1, Color(0.0, 0.0, 0.0, 0.0))
	grad.add_point(0.5, Color(0.75, 0.82, 0.95, 0.6))

	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.gradient = grad
	return tex
