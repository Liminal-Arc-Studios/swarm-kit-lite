@icon("res://addons/swarm_kit/icons/swarm_kit.svg")
class_name SwarmKitPickup
extends Node2D
## XP gem, coin or anything the player collects. No physics body: distance to
## the SwarmKitTarget is checked directly, which is cheap enough for 1,000+ pickups.
## On collection calls target.collect_pickup(kind, value) if the target has it,
## and emits collected.

signal collected(kind: StringName, value: int, by: Node2D)

@export var kind: StringName = &"xp"
@export var value: int = 1
## Starts flying to the target inside this distance. 0 = never.
@export var magnet_radius: float = 96.0
@export var magnet_speed: float = 420.0
@export var collect_radius: float = 16.0
## Pickups of the same kind within this distance merge after merge_delay_sec.
@export var merge_radius: float = 48.0
@export var merge_delay_sec: float = 10.0

var target: SwarmKitTarget
var pool: SwarmKitPool
var _magnet: bool = false
var _age: float = 0.0
var _merged: bool = false
var _base_scale: Vector2 = Vector2.ONE

static var _live: Array[SwarmKitPickup] = []


func _ready() -> void:
	_base_scale = scale


func _enter_tree() -> void:
	_live.append(self)


func _exit_tree() -> void:
	_live.erase(self)


func _on_pool_acquire() -> void:
	_magnet = false
	_age = 0.0
	_merged = false
	scale = _base_scale


## Pull every pickup to the target from anywhere (e.g. a vacuum power-up).
func start_magnet() -> void:
	_magnet = true


func _physics_process(delta: float) -> void:
	if target == null or not target.has_target():
		return
	_age += delta
	var goal := target.get_target_position()
	var d2 := global_position.distance_squared_to(goal)
	if not _magnet and magnet_radius > 0.0 and d2 <= magnet_radius * magnet_radius:
		_magnet = true
	if _magnet:
		global_position = global_position.move_toward(goal, magnet_speed * delta)
		d2 = global_position.distance_squared_to(goal)
	if d2 <= collect_radius * collect_radius:
		_collect()
	elif not _merged and merge_radius > 0.0 and _age >= merge_delay_sec:
		_try_merge()


func _collect() -> void:
	var who := target.get_target()
	if who and who.has_method(&"collect_pickup"):
		who.collect_pickup(kind, value)
	collected.emit(kind, value, who)
	_remove()


func _try_merge() -> void:
	_merged = true
	var r2 := merge_radius * merge_radius
	var absorbed := 0
	for other in _live.duplicate():
		if other == self or other._merged or other.kind != kind or other._magnet:
			continue
		if other.global_position.distance_squared_to(global_position) <= r2:
			value += other.value
			other._remove()
			absorbed += 1
	if absorbed > 0:
		scale = _base_scale * minf(1.0 + 0.15 * absorbed, 2.0)


func _remove() -> void:
	_merged = true
	set_physics_process(false)
	if pool:
		pool.release(self)
	else:
		queue_free()
	set_physics_process.call_deferred(true)


static func live_count() -> int:
	return _live.size()


static func magnet_all() -> void:
	for p in _live:
		p.start_magnet()
