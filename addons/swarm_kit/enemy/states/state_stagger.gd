class_name SwarmKitStateStagger
extends SwarmKitState
## Knockback that eases out, then back to Chase. SwarmKitEnemy.hit() enters this
## state when the hit has knockback and the enemy has a state named "Stagger".

@export var duration: float = 0.2
@export var next_state: StringName = &"Chase"
var knockback: Vector2 = Vector2.ZERO
var _t: float = 0.0


func _init() -> void:
	uses_update = false


func enter() -> void:
	_t = duration


func physics_update(delta: float) -> void:
	_t -= delta
	enemy.velocity = knockback * maxf(_t / duration, 0.0) if duration > 0.0 else Vector2.ZERO
	enemy.move_and_slide()
	if _t <= 0.0:
		machine.transition_to(next_state)
