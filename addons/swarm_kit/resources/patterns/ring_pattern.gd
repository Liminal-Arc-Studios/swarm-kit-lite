class_name SwarmKitRingPattern
extends SwarmKitSpawnPattern
## Evenly spaced ring around the target. Duskhold's "circle spawn".

@export var radius: float = 220.0
@export var random_rotation: bool = true


func get_positions(count: int, context: Dictionary) -> PackedVector2Array:
	var rng: RandomNumberGenerator = context["rng"]
	var center: Vector2 = context.get("target", Vector2.ZERO)
	var offset := rng.randf() * TAU if random_rotation else 0.0
	var out := PackedVector2Array()
	out.resize(count)
	for i in count:
		var a := offset + TAU * i / maxf(count, 1)
		out[i] = center + Vector2(cos(a), sin(a)) * radius
	return out
