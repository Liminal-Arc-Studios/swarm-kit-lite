class_name SwarmKitStateDeath
extends SwarmKitState
## Stops the enemy, plays an optional fade, then hands it back to the spawner.

@export var fade_time: float = 0.15
var _t: float = 0.0


func enter() -> void:
	_t = 0.0
	enemy.velocity = Vector2.ZERO
	enemy.set_collision_enabled(false)
	enemy.notify_died()
	if fade_time <= 0.0:
		enemy.despawn()


func update(delta: float) -> void:
	if fade_time <= 0.0:
		return
	_t += delta
	enemy.modulate.a = 1.0 - clampf(_t / fade_time, 0.0, 1.0)
	if _t >= fade_time and enemy.is_active():
		enemy.despawn()
