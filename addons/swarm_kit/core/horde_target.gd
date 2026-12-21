@icon("res://addons/swarm_kit/icons/swarm_kit.svg")
class_name SwarmKitTarget
extends Node
## Resolves what the horde chases once per frame, so hundreds of enemies
## don't each search the scene tree. Point it at a node, or a group.

## Explicit target. Takes priority over target_group.
@export var target_node: Node2D
## Used when target_node is empty: the first node in this group.
@export var target_group: StringName = &"player"

var _cached: Node2D
var _position: Vector2 = Vector2.ZERO


func _ready() -> void:
	# Run before enemies so they read this frame's position.
	process_priority = -100
	process_physics_priority = -100
	_refresh()


func _process(_delta: float) -> void:
	_refresh()


func _physics_process(_delta: float) -> void:
	_refresh()


func _refresh() -> void:
	if is_instance_valid(target_node):
		_cached = target_node
	elif not is_instance_valid(_cached) or not _cached.is_inside_tree():
		_cached = null
		if is_inside_tree() and target_group != &"":
			_cached = get_tree().get_first_node_in_group(target_group) as Node2D
	if _cached:
		_position = _cached.global_position


func get_target() -> Node2D:
	return _cached


func has_target() -> bool:
	return _cached != null


## Last known position (keeps the old value if the target disappears).
func get_target_position() -> Vector2:
	return _position
