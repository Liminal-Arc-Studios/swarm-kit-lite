class_name SwarmKitMarkerPattern
extends SwarmKitSpawnPattern
## Spawns at Marker2D (or any Node2D) nodes in a group, e.g. caves or gates.

@export var group: StringName = &"swarm_kit_spawn_points"
@export var jitter: float = 16.0


func get_positions(count: int, context: Dictionary) -> PackedVector2Array:
	var rng: RandomNumberGenerator = context["rng"]
	var spawner: Node = context.get("spawner")
	var points: Array[Node] = spawner.get_tree().get_nodes_in_group(group) if spawner else []
	var out := PackedVector2Array()
	out.resize(count)
	for i in count:
		var base: Vector2 = context.get("target", Vector2.ZERO)
		if not points.is_empty():
			base = (points[rng.randi() % points.size()] as Node2D).global_position
		out[i] = base + Vector2(rng.randf_range(-jitter, jitter), rng.randf_range(-jitter, jitter))
	return out
