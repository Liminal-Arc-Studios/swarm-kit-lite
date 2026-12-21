@icon("res://addons/swarm_kit/icons/swarm_kit.svg")
class_name SwarmKitSpawner
extends Node2D
## Runs a SwarmKitWaveSchedule: spawns full enemies (pooled SwarmKitEnemy scenes)
## and swarm fodder (SwarmKitSwarm), rolls elites, spawns bosses, drops pickups,
## and reports progress through signals. Nothing in your game needs to be an
## autoload.

signal wave_started(index: int, wave: SwarmKitWaveDef)
## Whole seconds left in the current wave (not emitted for count-based waves).
signal wave_time_tick(seconds_left: int)
signal wave_cleared(index: int)
signal all_waves_cleared
signal enemy_spawned(enemy: Node2D, def: SwarmKitEnemyDef)
## position is where it died. elite is null for normal and swarm enemies.
signal enemy_killed(def: SwarmKitEnemyDef, position: Vector2, elite: SwarmKitEliteModifier)
signal boss_spawned(enemy: Node2D, def: SwarmKitEnemyDef)
signal boss_killed(def: SwarmKitEnemyDef)

@export var schedule: SwarmKitWaveSchedule
@export var target: SwarmKitTarget
## Created automatically if empty.
@export var pool: SwarmKitPool
## Optional SwarmKitSwarm (Swarm Kit full version). Enemy types with use_swarm
## on are simulated there; without one they spawn their scene instead.
@export var swarm: Node2D
## Where full enemies are added. Empty = this node.
@export var enemy_parent: Node
@export var autostart: bool = false
## Go to the next wave automatically when one is cleared.
@export var auto_advance: bool = true
## Seed for reproducible runs. 0 = random.
@export var seed_value: int = 0

@export_group("Pickups")
@export var xp_pickup: PackedScene
@export var gold_pickup: PackedScene
## Where pickups are added. Empty = enemy_parent.
@export var pickup_parent: Node

var rng := RandomNumberGenerator.new()
var wave_index: int = -1
var wave: SwarmKitWaveDef
var running: bool = false
var paused: bool = false

var _time: float = 0.0
var _spawn_acc: float = 0.0
var _spawned_in_wave: int = 0
var _last_tick: int = -1
var _event_next: Array[float] = []
var _hp_scale: float = 1.0
var _damage_scale: float = 1.0
var _rate_scale: float = 1.0
var _boss_def: SwarmKitEnemyDef
var _boss_alive: bool = false
var _boss_phase: bool = false
var _break_left: float = 0.0
var _alive_nodes: int = 0
var _default_pattern := SwarmKitEdgePattern.new()


func _ready() -> void:
	if seed_value != 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	if pool == null:
		pool = SwarmKitPool.new()
		pool.name = &"SwarmKitPool"
		add_child(pool)
	if swarm:
		swarm.connect(&"swarm_enemy_killed", _on_swarm_killed)
	if autostart:
		start.call_deferred()


# --- Public API -------------------------------------------------------------

func start(from_wave: int = 0) -> void:
	running = true
	paused = false
	_begin_wave(from_wave)


func stop() -> void:
	running = false


func pause(on: bool = true) -> void:
	paused = on


func skip_to(index: int) -> void:
	_begin_wave(index)


## Living enemies from this spawner (full + swarm).
func alive_count() -> int:
	return _alive_nodes + (int(swarm.call(&"alive_count")) if swarm else 0)


func seconds_left() -> float:
	if wave == null or wave.duration_sec <= 0.0:
		return -1.0
	return maxf(wave.duration_sec - _time, 0.0)


## Spawn one enemy right now, outside the schedule.
func spawn_now(def: SwarmKitEnemyDef, at: Vector2, elite: SwarmKitEliteModifier = null) -> Node2D:
	return _spawn(def, at, elite)


# --- Wave flow --------------------------------------------------------------

func _begin_wave(index: int) -> void:
	wave_index = index
	wave = schedule.get_wave(index) if schedule else null
	if wave == null:
		running = false
		all_waves_cleared.emit()
		return
	var loops := schedule.loops_for(index)
	_hp_scale = wave.hp_scale * pow(schedule.per_loop_hp_scale, loops)
	_damage_scale = wave.damage_scale * pow(schedule.per_loop_damage_scale, loops)
	_rate_scale = pow(schedule.per_loop_rate_scale, loops)
	_time = 0.0
	_spawn_acc = 0.0
	_spawned_in_wave = 0
	_last_tick = -1
	_boss_def = wave.boss
	_boss_alive = false
	_boss_phase = false
	_break_left = 0.0
	_event_next.clear()
	for e in wave.events:
		_event_next.append(e.at_time_sec if e else INF)
	wave_started.emit(index, wave)


func _end_wave() -> void:
	var finished := wave_index
	wave = null
	wave_cleared.emit(finished)
	if not running:
		return
	if auto_advance:
		if schedule.break_between_waves_sec > 0.0:
			_break_left = schedule.break_between_waves_sec
		else:
			_begin_wave(finished + 1)
	else:
		running = false


func _process(delta: float) -> void:
	if not running or paused:
		return
	if wave == null:
		if _break_left > 0.0:
			_break_left -= delta
			if _break_left <= 0.0:
				_begin_wave(wave_index + 1)
		return
	_time += delta
	var timed := wave.duration_sec > 0.0
	# Timer and end conditions.
	if timed and not _boss_phase:
		var left := int(ceil(wave.duration_sec - _time))
		if left != _last_tick and left >= 0:
			_last_tick = left
			wave_time_tick.emit(left)
		if _time >= wave.duration_sec:
			if _boss_def:
				_boss_phase = true
				_spawn_boss()
			else:
				_end_wave()
				return
	if not timed and _spawned_in_wave >= wave.total_count and alive_count() == 0 and not _boss_alive:
		if _boss_def and not _boss_phase:
			_boss_phase = true
			_spawn_boss()
		else:
			_end_wave()
			return
	# Regular spawning.
	var can_spawn := timed or _spawned_in_wave < wave.total_count
	if can_spawn:
		var progress := clampf(_time / wave.duration_sec, 0.0, 1.0) if timed else float(_spawned_in_wave) / maxf(wave.total_count, 1)
		var rate := wave.spawn_rate * _rate_scale
		if wave.rate_curve:
			rate *= wave.rate_curve.sample(progress)
		_spawn_acc += rate * delta
		var n := int(_spawn_acc)
		if n > 0:
			_spawn_acc -= n
			if not timed:
				n = mini(n, wave.total_count - _spawned_in_wave)
			if wave.max_alive > 0:
				n = mini(n, wave.max_alive - alive_count())
			if n > 0:
				_spawn_batch(n, wave.pattern, wave.entries)
	# Scheduled events.
	for k in _event_next.size():
		if _time >= _event_next[k]:
			var e: SwarmKitWaveEvent = wave.events[k]
			_spawn_batch(e.count, e.pattern, e.entries if not e.entries.is_empty() else wave.entries)
			_event_next[k] = _event_next[k] + e.repeat_every_sec if e.repeat_every_sec > 0.0 else INF


func _spawn_batch(count: int, pattern: SwarmKitSpawnPattern, entries: Array[SwarmKitSpawnEntry]) -> void:
	if entries.is_empty() or count <= 0:
		return
	var pts := (pattern if pattern else _default_pattern).get_positions(count, _context())
	for p in pts:
		var def := _pick(entries)
		if def == null:
			continue
		var elite: SwarmKitEliteModifier = null
		if not def.use_swarm and wave.elite_chance > 0.0 and not wave.elite_modifiers.is_empty() and rng.randf() < wave.elite_chance:
			elite = wave.elite_modifiers[rng.randi() % wave.elite_modifiers.size()]
		_spawn(def, p, elite)
		_spawned_in_wave += 1


func _spawn_boss() -> void:
	var pts := (wave.boss_pattern if wave.boss_pattern else _default_pattern).get_positions(1, _context())
	var b := _spawn(_boss_def, pts[0], null)
	if b:
		_boss_alive = true
		boss_spawned.emit(b, _boss_def)


func _spawn(def: SwarmKitEnemyDef, at: Vector2, elite: SwarmKitEliteModifier) -> Node2D:
	if def.use_swarm and swarm:
		if int(swarm.call(&"spawn", def, at, _hp_scale, _damage_scale)) >= 0:
			enemy_spawned.emit(null, def)
		return null
	if def.scene == null:
		push_warning("SwarmKit: enemy '%s' has no scene (and no SwarmKitSwarm to run it)." % def.id)
		return null
	var e := pool.acquire(def.scene) as Node2D
	var parent := enemy_parent if enemy_parent else self
	e.global_position = at
	parent.add_child(e)
	e.global_position = at
	if e is SwarmKitEnemy:
		var he := e as SwarmKitEnemy
		he.target = target
		he.spawner = self
		he.setup(def, _hp_scale, _damage_scale, elite)
		if not he.died.is_connected(_on_enemy_died):
			he.died.connect(_on_enemy_died)
	_alive_nodes += 1
	enemy_spawned.emit(e, def)
	return e


func _pick(entries: Array[SwarmKitSpawnEntry]) -> SwarmKitEnemyDef:
	var total := 0.0
	for en in entries:
		if en and en.enemy:
			total += en.weight
	if total <= 0.0:
		return null
	var roll := rng.randf() * total
	for en in entries:
		if en and en.enemy:
			roll -= en.weight
			if roll <= 0.0:
				return en.enemy
	return entries[-1].enemy


func _context() -> Dictionary:
	var tpos := target.get_target_position() if target else global_position
	var view := Rect2(tpos - Vector2(640, 360), Vector2(1280, 720))
	var vp := get_viewport()
	if vp:
		var cam := vp.get_camera_2d()
		var size := vp.get_visible_rect().size
		if cam:
			var world_size := size / cam.zoom
			view = Rect2(cam.get_screen_center_position() - world_size * 0.5, world_size)
		elif size.x > 1.0 and size.y > 1.0:
			view = Rect2(tpos - size * 0.5, size)
	return {"target": tpos, "view_rect": view, "spawner": self, "rng": rng}


# --- Deaths and rewards -----------------------------------------------------

func _on_enemy_died(e: SwarmKitEnemy) -> void:
	var mult := e.elite.reward_mult if e.elite else 1.0
	_drop(e.def, e.global_position, mult)
	enemy_killed.emit(e.def, e.global_position, e.elite)
	if e.def == _boss_def and _boss_alive:
		_boss_alive = false
		boss_killed.emit(e.def)
		if _boss_phase and wave:
			_end_wave()


func _on_swarm_killed(def: SwarmKitEnemyDef, at: Vector2) -> void:
	_drop(def, at, 1.0)
	enemy_killed.emit(def, at, null)


## Called by SwarmKitEnemy.despawn().
func _release_enemy(e: SwarmKitEnemy) -> void:
	_alive_nodes = maxi(_alive_nodes - 1, 0)
	pool.release(e)


func _drop(def: SwarmKitEnemyDef, at: Vector2, mult: float) -> void:
	if xp_pickup and def.xp_value > 0:
		_make_pickup(xp_pickup, at, roundi(def.xp_value * mult))
	if gold_pickup and def.gold_value > 0:
		_make_pickup(gold_pickup, at + Vector2(rng.randf_range(-6, 6), rng.randf_range(-6, 6)), roundi(def.gold_value * mult))


func _make_pickup(scene: PackedScene, at: Vector2, value: int) -> void:
	var p := pool.acquire(scene) as Node2D
	if p is SwarmKitPickup:
		(p as SwarmKitPickup).value = value
		(p as SwarmKitPickup).target = target
		(p as SwarmKitPickup).pool = pool
	var parent := pickup_parent if pickup_parent else (enemy_parent if enemy_parent else self)
	parent.add_child.call_deferred(p)
	p.set_deferred(&"global_position", at)
