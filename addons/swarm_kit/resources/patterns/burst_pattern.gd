class_name SwarmKitBurstPattern
extends SwarmKitSpawnPattern
## A tight cluster at one random point off-screen, like a pack arriving together.

@export var spread: float = 48.0
@export var margin: float = 96.0


func get_positions(count: int, context: Dictionary) -> PackedVector2Array:
	var rng: RandomNumberGenerator = context["rng"]
	var edge := SwarmKitEdgePattern.new()
	edge.margin = margin
	var center := edge.get_positions(1, context)[0]
	var out := PackedVector2Array()
	out.resize(count)
	for i in count:
		out[i] = center + Vector2(rng.randf_range(-spread, spread), rng.randf_range(-spread, spread))
	return out
