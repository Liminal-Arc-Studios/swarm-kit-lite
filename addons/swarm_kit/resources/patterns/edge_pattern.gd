class_name SwarmKitEdgePattern
extends SwarmKitSpawnPattern
## Spawns just outside the visible screen, on a random edge.

## Distance beyond the screen edge, in pixels.
@export var margin: float = 64.0


func get_positions(count: int, context: Dictionary) -> PackedVector2Array:
	var rng: RandomNumberGenerator = context["rng"]
	var rect: Rect2 = context.get("view_rect", Rect2(-640, -360, 1280, 720))
	rect = rect.grow(margin)
	var out := PackedVector2Array()
	out.resize(count)
	var perimeter := 2.0 * (rect.size.x + rect.size.y)
	for i in count:
		var d := rng.randf() * perimeter
		var p: Vector2
		if d < rect.size.x:
			p = Vector2(rect.position.x + d, rect.position.y)
		elif d < rect.size.x + rect.size.y:
			p = Vector2(rect.end.x, rect.position.y + d - rect.size.x)
		elif d < 2.0 * rect.size.x + rect.size.y:
			p = Vector2(rect.end.x - (d - rect.size.x - rect.size.y), rect.end.y)
		else:
			p = Vector2(rect.position.x, rect.end.y - (d - 2.0 * rect.size.x - rect.size.y))
		out[i] = p
	return out
