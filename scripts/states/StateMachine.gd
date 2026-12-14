class_name StateMachine
extends Node
## Finite State Machine that delegates lifecycle callbacks to the active child State.

@export var initial_state: State

var current_state: State
var states: Dictionary[StringName, State] = {}


func _ready() -> void:
	for child: Node in get_children():
		if child is State:
			var state_node: State = child as State
			states[state_node.name] = state_node
			state_node.transitioned.connect(_on_child_transition)

	if initial_state != null:
		initial_state.enter()
		current_state = initial_state


func _process(delta: float) -> void:
	if current_state != null:
		current_state.update(delta)


func _physics_process(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
	if current_state != null:
		current_state.handle_input(event)


func _on_child_transition(state: State, new_state_name: StringName) -> void:
	if state != current_state:
		return

	var new_state: State = states.get(new_state_name, null)
	if new_state == null:
		push_warning("StateMachine: Unknown state '%s'" % new_state_name)
		return

	if current_state != null:
		current_state.exit()

	new_state.enter()
	current_state = new_state
