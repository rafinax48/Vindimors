class_name DialogueBox
extends CanvasLayer
## Hollow Knight-inspired upper gothic dialogue bar with typewriter effect, filigree ornaments, and morality hooks.

signal dialogue_started
signal dialogue_finished(action: String)

@export var chars_per_second: float = 45.0

@onready var root_control: Control = $Root
@onready var speaker_label: Label = %SpeakerLabel
@onready var body_label: RichTextLabel = %BodyLabel
@onready var choices_container: VBoxContainer = %ChoicesContainer
@onready var bottom_ornament: TextureRect = %BottomOrnament
@onready var continue_hint: Label = %ContinueHint

var _nodes: Dictionary = {}
var _current_node: Dictionary = {}
var _is_open: bool = false
var _is_typing: bool = false
var _typed_chars: float = 0.0
var _total_chars: int = 0
var _just_opened: bool = false
var _hint_pulse_time: float = 0.0
var _fade_tween: Tween


func _ready() -> void:
	add_to_group("dialogue_box")
	root_control.visible = false


func _process(delta: float) -> void:
	if _just_opened:
		_just_opened = false
		return
	if not _is_open:
		return

	if _is_typing:
		_typed_chars += chars_per_second * delta
		var visible_count: int = mini(_total_chars, int(_typed_chars))
		body_label.visible_characters = visible_count
		if visible_count >= _total_chars:
			_finish_typing()
	elif not _has_choices() and continue_hint.visible:
		_hint_pulse_time += delta * 3.5
		continue_hint.modulate.a = 0.7 + 0.25 * sin(_hint_pulse_time)


func _unhandled_input(event: InputEvent) -> void:
	if not _is_open or _just_opened:
		return

	if event.is_action_pressed("interact") or event.is_action_pressed("ui_accept"):
		if _is_typing:
			body_label.visible_characters = _total_chars
			_finish_typing()
			get_viewport().set_input_as_handled()
		elif not _has_choices():
			var next_id: String = str(_current_node.get("next", ""))
			if next_id.is_empty():
				_close_dialogue("")
			else:
				_goto_node(next_id)
			get_viewport().set_input_as_handled()


func start_from_file(json_path: String) -> void:
	if _is_open:
		return
	if not FileAccess.file_exists(json_path):
		push_error("DialogueBox: File not found: %s" % json_path)
		return

	var raw_text: String = FileAccess.get_file_as_string(json_path)
	var parsed: Variant = JSON.parse_string(raw_text)
	if not (parsed is Dictionary):
		push_error("DialogueBox: Invalid JSON in %s" % json_path)
		return

	var graph: Dictionary = parsed as Dictionary
	var nodes_val: Variant = graph.get("nodes", {})
	if not (nodes_val is Dictionary):
		push_error("DialogueBox: Missing 'nodes' dictionary in %s" % json_path)
		return

	_nodes = nodes_val as Dictionary
	var start_id: String = str(graph.get("start", ""))
	if start_id.is_empty() or not _nodes.has(start_id):
		push_error("DialogueBox: Invalid start node '%s' in %s" % [start_id, json_path])
		return

	_open_box()
	_goto_node(start_id)


func start_lines(lines: Array[Dictionary], end_action: String = "") -> void:
	if _is_open or lines.is_empty():
		return

	var built_nodes: Dictionary = {}
	var count: int = lines.size()
	for i: int in range(count):
		var entry: Dictionary = lines[i]
		var next_key: String = "line_%d" % (i + 1) if i + 1 < count else "end"
		built_nodes["line_%d" % i] = {
			"speaker": str(entry.get("speaker", "")),
			"text": str(entry.get("text", "")),
			"next": next_key,
		}
	built_nodes["end"] = {
		"end": true,
		"action": end_action,
	}

	_nodes = built_nodes
	_open_box()
	_goto_node("line_0")


func _open_box() -> void:
	_is_open = true
	_just_opened = true
	root_control.visible = true
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	root_control.modulate.a = 0.0
	_fade_tween = create_tween()
	_fade_tween.tween_property(root_control, "modulate:a", 1.0, 0.18)
	GameState.set_mode(GameState.Mode.DIALOGUE)
	dialogue_started.emit()


func _goto_node(node_id: String) -> void:
	if not _nodes.has(node_id):
		push_warning("DialogueBox: Node '%s' not found." % node_id)
		_close_dialogue("")
		return

	var node_val: Variant = _nodes.get(node_id, {})
	if not (node_val is Dictionary):
		_close_dialogue("")
		return

	_current_node = node_val as Dictionary
	if bool(_current_node.get("end", false)):
		var action: String = str(_current_node.get("action", ""))
		_close_dialogue(action)
		return

	_clear_choices()
	continue_hint.visible = false
	_hint_pulse_time = 0.0

	var speaker_text: String = str(_current_node.get("speaker", ""))
	speaker_label.text = speaker_text
	speaker_label.visible = not speaker_text.is_empty()

	body_label.text = str(_current_node.get("text", ""))
	_total_chars = body_label.get_total_character_count()
	_typed_chars = 0.0
	body_label.visible_characters = 0
	_is_typing = _total_chars > 0

	if not _is_typing:
		_finish_typing()


func _finish_typing() -> void:
	_is_typing = false
	if _has_choices():
		_populate_choices()
	else:
		continue_hint.modulate.a = 0.8
		continue_hint.visible = true


func _has_choices() -> bool:
	var choices_val: Variant = _current_node.get("choices", [])
	return choices_val is Array and (choices_val as Array).size() > 0


func _populate_choices() -> void:
	_clear_choices()
	var choices_val: Variant = _current_node.get("choices", [])
	if not (choices_val is Array):
		return

	var style_normal: StyleBoxFlat = _make_choice_style(Color(0.0, 0.0, 0.0, 0.0))
	var style_highlight: StyleBoxFlat = _make_choice_style(Color(0.85, 0.88, 0.98, 0.16))
	var style_pressed: StyleBoxFlat = _make_choice_style(Color(0.85, 0.88, 0.98, 0.28))
	var choice_font: Font = speaker_label.get_theme_font("font")

	var choices: Array = choices_val as Array
	var first_button: Button = null
	for entry: Variant in choices:
		if not (entry is Dictionary):
			continue
		var choice: Dictionary = entry as Dictionary
		var btn: Button = Button.new()
		btn.text = "✦  " + str(choice.get("text", "..."))
		btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
		btn.focus_mode = Control.FOCUS_ALL
		btn.add_theme_stylebox_override("normal", style_normal)
		btn.add_theme_stylebox_override("hover", style_highlight)
		btn.add_theme_stylebox_override("focus", style_highlight)
		btn.add_theme_stylebox_override("pressed", style_pressed)
		btn.add_theme_color_override("font_color", Color(0.84, 0.86, 0.94, 0.9))
		btn.add_theme_color_override("font_focus_color", Color(1.0, 1.0, 1.0, 1.0))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0, 1.0))
		btn.add_theme_font_size_override("font_size", 11)
		if choice_font != null:
			btn.add_theme_font_override("font", choice_font)
		btn.pressed.connect(_on_choice_selected.bind(choice))
		choices_container.add_child(btn)
		if first_button == null:
			first_button = btn

	if first_button != null:
		first_button.grab_focus()


func _make_choice_style(bg_color: Color) -> StyleBoxFlat:
	var sb: StyleBoxFlat = StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.content_margin_left = 12.0
	sb.content_margin_right = 12.0
	sb.content_margin_top = 2.0
	sb.content_margin_bottom = 2.0
	sb.corner_radius_top_left = 2
	sb.corner_radius_top_right = 2
	sb.corner_radius_bottom_left = 2
	sb.corner_radius_bottom_right = 2
	return sb


func _on_choice_selected(choice: Dictionary) -> void:
	var revenge_delta: int = int(choice.get("revenge", 0))
	if revenge_delta > 0:
		GameState.add_revenge(revenge_delta)

	var mercy_delta: int = int(choice.get("mercy", 0))
	if mercy_delta > 0:
		GameState.add_mercy(mercy_delta)

	var flag_name: String = str(choice.get("set_flag", ""))
	if not flag_name.is_empty():
		GameState.set_flag(flag_name, true)

	var target_id: String = str(choice.get("to", ""))
	if target_id.is_empty():
		_close_dialogue("")
	else:
		_goto_node(target_id)


func _clear_choices() -> void:
	for child: Node in choices_container.get_children():
		child.queue_free()


func _close_dialogue(action: String) -> void:
	_clear_choices()
	_is_open = false
	_is_typing = false
	root_control.visible = false
	GameState.set_mode(GameState.Mode.EXPLORATION)
	dialogue_finished.emit(action)
