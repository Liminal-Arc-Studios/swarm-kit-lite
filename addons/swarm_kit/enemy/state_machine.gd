class_name SwarmKitStateMachine
extends Node
## Minimal state machine for SwarmKitEnemy. States are child SwarmKitState nodes,
## addressed by node name: machine.transition_to(&"Chase").

signal state_changed(from: StringName, to: StringName)

var current: SwarmKitState
var _states: Dictionary = {}  # StringName -> SwarmKitState


func setup(owner_enemy: SwarmKitEnemy) -> void:
	_states.clear()
	for child in get_children():
		if child is SwarmKitState:
			child.enemy = owner_enemy
			child.machine = self
			_states[StringName(child.name)] = child


## Restart from the first state (used when an enemy comes out of the pool).
func reset() -> void:
	if current:
		current.exit()
	current = null
	for child in get_children():
		if child is SwarmKitState:
			current = child
			set_process(current.uses_update)
			current.enter()
			return


func has_state(state_name: StringName) -> bool:
	return _states.has(state_name)


func get_state(state_name: StringName) -> SwarmKitState:
	return _states.get(state_name)


func transition_to(state_name: StringName) -> void:
	var next: SwarmKitState = _states.get(state_name)
	if next == null or next == current:
		return
	var from := StringName(current.name) if current else &""
	if current:
		current.exit()
	current = next
	set_process(current.uses_update)
	current.enter()
	state_changed.emit(from, state_name)


func current_name() -> StringName:
	return StringName(current.name) if current else &""


func _process(delta: float) -> void:
	if current:
		current.update(delta)


func _physics_process(delta: float) -> void:
	if current:
		current.physics_update(delta)
