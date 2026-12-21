class_name SwarmKitStateSpawn
extends SwarmKitState
## Short fade-in, then Chase.

@export var duration: float = 0.3
@export var next_state: StringName = &"Chase"
var _t: float = 0.0


func enter() -> void:
	_t = 0.0
	enemy.modulate.a = 0.0 if duration > 0.0 else 1.0
	enemy.velocity = Vector2.ZERO


func update(delta: float) -> void:
	_t += delta
	enemy.modulate.a = clampf(_t / duration, 0.0, 1.0) if duration > 0.0 else 1.0
	if _t >= duration:
		enemy.modulate.a = 1.0
		machine.transition_to(next_state)
