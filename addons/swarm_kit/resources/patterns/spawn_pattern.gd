class_name SwarmKitSpawnPattern
extends Resource
## Base class for spawn placement. Override get_positions().


## context keys: "target" (Vector2), "view_rect" (Rect2, world space),
## "spawner" (Node2D), "rng" (RandomNumberGenerator)
func get_positions(count: int, context: Dictionary) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(count)
	out.fill(context.get("target", Vector2.ZERO))
	return out
