class_name SwarmKitTestCase
extends RefCounted
## Base for Swarm Kit tests. Each test_* method may await.

var tree: SceneTree
var root: Window
var failures: Array[String] = []
var current := ""


func check(cond: bool, msg: String) -> void:
	if not cond:
		failures.append("%s: %s" % [current, msg])


func frames(n: int) -> void:
	for i in n:
		await tree.physics_frame
		await tree.process_frame


class FakePlayer extends Node2D:
	var hits := 0
	var taken := 0.0
	var xp := 0
	func take_hit(a, _src): hits += 1; taken += a
	func collect_pickup(kind, value): if kind == &"xp": xp += value


## Builds player, target, spawner and (when available) a SwarmKitSwarm.
func make_world() -> Dictionary:
	var w := Node2D.new()
	root.add_child(w)
	var p := FakePlayer.new()
	p.add_to_group("player")
	w.add_child(p)
	var t := SwarmKitTarget.new()
	w.add_child(t)
	var s: Node2D = null
	if ResourceLoader.exists("res://addons/swarm_kit/swarm/horde_swarm.gd"):
		s = load("res://addons/swarm_kit/swarm/horde_swarm.gd").new()
		s.set(&"target", t)
		w.add_child(s)
	var sp := SwarmKitSpawner.new()
	sp.target = t
	sp.swarm = s
	sp.seed_value = 1234
	w.add_child(sp)
	return {"world": w, "player": p, "target": t, "swarm": s, "spawner": sp}


func node_def(hp := 10.0) -> SwarmKitEnemyDef:
	var d := SwarmKitEnemyDef.new()
	d.id = &"grunt"; d.max_hp = hp; d.speed = 100; d.xp_value = 2
	d.scene = load("res://addons/swarm_kit/demo/basic_enemy.tscn")
	return d


func swarm_def(hp := 2.0) -> SwarmKitEnemyDef:
	var d := SwarmKitEnemyDef.new()
	d.id = &"bat"; d.max_hp = hp; d.use_swarm = true; d.speed = 50
	d.scene = load("res://addons/swarm_kit/demo/basic_enemy.tscn")
	return d


func entry(d: SwarmKitEnemyDef, w := 1.0) -> SwarmKitSpawnEntry:
	var e := SwarmKitSpawnEntry.new(); e.enemy = d; e.weight = w
	return e
