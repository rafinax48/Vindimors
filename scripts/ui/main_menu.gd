class_name MainMenu
extends Control
## Atmospheric dark-gothic main menu with keyboard/gamepad focus and audio bus settings.

const FIRST_ROOM_PATH: String = "res://scenes/world/prologue_dungeon.tscn"

@onready var main_buttons_box: VBoxContainer = %MainButtons
@onready var start_button: Button = %StartButton
@onready var settings_button: Button = %SettingsButton
@onready var quit_button: Button = %QuitButton
@onready var settings_panel: PanelContainer = %SettingsPanel
@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SfxSlider
@onready var back_button: Button = %BackButton


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	GameState.set_mode(GameState.Mode.PAUSED)

	start_button.pressed.connect(_on_start_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	back_button.pressed.connect(_on_back_pressed)

	master_slider.value = _get_bus_linear(&"Master")
	music_slider.value = _get_bus_linear(&"Music")
	sfx_slider.value = _get_bus_linear(&"SFX")

	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)

	settings_panel.visible = false
	main_buttons_box.visible = true
	start_button.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if settings_panel.visible and event.is_action_pressed("ui_cancel"):
		_on_back_pressed()
		get_viewport().set_input_as_handled()


func _on_start_pressed() -> void:
	GameState.reset_state()
	get_tree().change_scene_to_file(FIRST_ROOM_PATH)


func _on_settings_pressed() -> void:
	main_buttons_box.visible = false
	settings_panel.visible = true
	master_slider.grab_focus()


func _on_back_pressed() -> void:
	settings_panel.visible = false
	main_buttons_box.visible = true
	settings_button.grab_focus()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_master_changed(value: float) -> void:
	AudioManager.set_bus_volume(&"Master", value)


func _on_music_changed(value: float) -> void:
	AudioManager.set_bus_volume(&"Music", value)


func _on_sfx_changed(value: float) -> void:
	AudioManager.set_bus_volume(&"SFX", value)


func _get_bus_linear(bus_name: StringName) -> float:
	var bus_idx: int = AudioServer.get_bus_index(bus_name)
	if bus_idx == -1 or AudioServer.is_bus_mute(bus_idx):
		return 0.0
	return clampf(AudioServer.get_bus_volume_linear(bus_idx), 0.0, 1.0)
