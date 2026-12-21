class_name SwarmKitStateAttack
extends SwarmKitState
## Contact attack on a cooldown while the target stays in range.
## Override enemy.perform_attack() for ranged or special attacks.

## Leave range by this factor before returning to Chase (prevents jitter).
@export var leave_range_mult: float = 1.5
@export var chase_state: StringName = &"Chase"
var _cooldown: float = 0.0


func _init() -> void:
	uses_update = false


func enter() -> void:
	enemy.velocity = Vector2.ZERO
	_cooldown = 0.0


func physics_update(delta: float) -> void:
	if not enemy.target or not enemy.target.has_target():
		machine.transition_to(chase_state)
		return
	var goal := enemy.target.get_target_position()
	var r := enemy.attack_range * leave_range_mult
	if enemy.global_position.distance_squared_to(goal) > r * r:
		machine.transition_to(chase_state)
		return
	_cooldown -= delta
	if _cooldown <= 0.0:
		enemy.perform_attack()
		_cooldown = enemy.attack_cooldown
