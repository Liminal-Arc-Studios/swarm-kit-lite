@icon("res://addons/swarm_kit/icons/swarm_kit.svg")
class_name SwarmKitPool
extends Node
## Reuses scene instances instead of creating and freeing them during play.
## Pooled nodes may implement _on_pool_acquire() and _on_pool_release().

## Optional warm-up: PackedScene -> how many instances to create at _ready.
@export var prewarm: Dictionary = {}

var _free: Dictionary = {}  # PackedScene -> Array[Node]
var _created: int = 0
var _all_ids: PackedInt64Array = PackedInt64Array()  # every instance this pool made


func _ready() -> void:
	for scene in prewarm:
		warm(scene, int(prewarm[scene]))


func warm(scene: PackedScene, count: int) -> void:
	var list: Array = _free.get_or_add(scene, [])
	for i in count:
		var n := scene.instantiate()
		n.set_meta(&"_swarm_kit_scene", scene)
		_created += 1
		_all_ids.append(n.get_instance_id())
		list.append(n)


## Returns a node ready to be added to the tree. The caller adds it.
func acquire(scene: PackedScene) -> Node:
	var list: Array = _free.get_or_add(scene, [])
	var n: Node
	while not list.is_empty() and n == null:
		var candidate = list.pop_back()
		if is_instance_valid(candidate):
			n = candidate
	if n == null:
		n = scene.instantiate()
		n.set_meta(&"_swarm_kit_scene", scene)
		_created += 1
		_all_ids.append(n.get_instance_id())
	# A node released this frame may still be waiting for its deferred removal.
	if n.get_parent():
		n.get_parent().remove_child(n)
	if n.has_method(&"_on_pool_acquire"):
		n._on_pool_acquire()
	return n


## Takes a node back. It is removed from the tree (deferred) and kept for reuse.
## Nodes that did not come from a pool are freed instead.
func release(n: Node) -> void:
	if not is_instance_valid(n):
		return
	if not n.has_meta(&"_swarm_kit_scene"):
		n.queue_free()
		return
	if n.has_method(&"_on_pool_release"):
		n._on_pool_release()
	var scene: PackedScene = n.get_meta(&"_swarm_kit_scene")
	(_free.get_or_add(scene, []) as Array).append(n)
	if n.is_inside_tree():
		n.get_parent().remove_child.call_deferred(n)


func free_count(scene: PackedScene) -> int:
	return (_free.get(scene, []) as Array).size()


func created_count() -> int:
	return _created


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		clear()


## Frees every instance this pool made that is not in the scene tree
## (idle ones, and ones still waiting for a deferred add or removal).
func clear() -> void:
	for id in _all_ids:
		var n := instance_from_id(id) as Node
		if n and not n.is_inside_tree():
			if n.get_parent():
				n.get_parent().remove_child(n)
			n.free()
	_all_ids.clear()
	_free.clear()
