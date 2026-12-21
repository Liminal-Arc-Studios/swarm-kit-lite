class_name SwarmKitDamage
extends RefCounted
## Single hook for all damage the kit deals. Replace `resolver` to plug in
## your own armor, crits or resistances:
##     SwarmKitDamage.resolver = func(amount, attacker, victim): return my_formula(...)

static var resolver: Callable = Callable()


static func resolve(amount: float, attacker: Object, victim: Object) -> float:
	if resolver.is_valid():
		return float(resolver.call(amount, attacker, victim))
	return maxf(amount, 0.0)


## Calls victim.take_hit(amount, attacker) if the victim implements it.
static func apply_to(victim: Object, amount: float, attacker: Object) -> void:
	if victim == null or not victim.has_method(&"take_hit"):
		return
	victim.take_hit(resolve(amount, attacker, victim), attacker)
