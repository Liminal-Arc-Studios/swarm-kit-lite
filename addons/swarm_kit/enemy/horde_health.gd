class_name SwarmKitHealth
extends Node
## Hit points for enemies (and anything else). Pool-friendly: call reset().

signal damaged(amount: float)
signal healed(amount: float)
signal died

@export var max_hp: float = 10.0
var current_hp: float = 10.0


func _ready() -> void:
	current_hp = max_hp


func reset(new_max: float = -1.0) -> void:
	if new_max > 0.0:
		max_hp = new_max
	current_hp = max_hp


func take_damage(amount: float) -> float:
	if current_hp <= 0.0 or amount <= 0.0:
		return 0.0
	var dealt := minf(amount, current_hp)
	current_hp -= dealt
	damaged.emit(dealt)
	if current_hp <= 0.0:
		died.emit()
	return dealt


func heal(amount: float) -> void:
	if current_hp <= 0.0 or amount <= 0.0:
		return
	var before := current_hp
	current_hp = minf(current_hp + amount, max_hp)
	if current_hp > before:
		healed.emit(current_hp - before)


func is_dead() -> bool:
	return current_hp <= 0.0


func get_percent() -> float:
	return current_hp / max_hp if max_hp > 0.0 else 0.0
