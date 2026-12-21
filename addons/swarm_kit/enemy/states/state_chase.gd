class_name SwarmKitStateChase
extends SwarmKitState
## Moves toward the target. Uses the enemy's NavigationAgent2D when it has one
## and use_navigation is on; otherwise moves straight (much cheaper).

@export var use_navigation: bool = true
## Seconds between navigation path refreshes.
@export var repath_interval: float = 0.25
@export var attack_state: StringName = &"Attack"
var _repath: float = 0.0


func _init() -> void:
	uses_update = false


func enter() -> void:
	_repath = 0.0


func physics_update(delta: float) -> void:
	if not enemy.target or not enemy.target.has_target():
		enemy.velocity = Vector2.ZERO
		return
	var goal := enemy.target.get_target_position()
	var dir: Vector2
	var nav := enemy.nav_agent
	if use_navigation and nav:
		_repath -= delta
		if _repath <= 0.0:
			nav.target_position = goal
			_repath = repath_interval
		if nav.is_navigation_finished():
			dir = enemy.global_position.direction_to(goal)
		else:
			dir = enemy.global_position.direction_to(nav.get_next_path_position())
	else:
		dir = enemy.global_position.direction_to(goal)
	enemy.velocity = dir * enemy.speed
	enemy.move_and_slide()
	enemy.face(dir.x)
	if enemy.global_position.distance_squared_to(goal) <= enemy.attack_range * enemy.attack_range:
		machine.transition_to(attack_state)
