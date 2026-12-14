class_name State
extends Node
## Base class for states managed by a StateMachine.

signal transitioned(state: State, new_state_name: StringName)


func enter() -> void:
	pass


func exit() -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass


func handle_input(_event: InputEvent) -> void:
	pass
