extends SwarmKitTestCase
## Core tests (lite and full).


func test_pool_reuses_instances() -> void:
	var pool := SwarmKitPool.new()
	root.add_child(pool)
	var scene: PackedScene = load("res://addons/swarm_kit/pickups/xp_gem.tscn")
	var a := pool.acquire(scene)
	root.add_child(a)
	pool.release(a)
	await frames(1)
	check(not a.is_inside_tree(), "released node should leave the tree")
	var b := pool.acquire(scene)
	check(a == b, "pool should hand back the same instance")
	check(pool.created_count() == 1, "only one instance should be created")
	b.free()


func test_schedule_looping() -> void:
	var s := SwarmKitWaveSchedule.new()
	var w1 := SwarmKitWaveDef.new(); var w2 := SwarmKitWaveDef.new()
	s.waves = [w1, w2]
	check(s.get_wave(1) == w2, "index 1 is the second wave")
	check(s.get_wave(2) == null, "no loop: past the end is null")
	s.loop_last = true
	check(s.get_wave(5) == w2, "loop repeats last wave")
	check(s.loops_for(1) == 0 and s.loops_for(3) == 2, "loop count")


func test_ring_pattern_radius() -> void:
	var r := SwarmKitRingPattern.new(); r.radius = 100
	var rng := RandomNumberGenerator.new()
	var pts := r.get_positions(12, {"target": Vector2(50, 50), "rng": rng})
	check(pts.size() == 12, "12 points")
	for p in pts:
		check(absf(p.distance_to(Vector2(50, 50)) - 100.0) < 0.01, "on the ring")


func test_edge_pattern_outside_view() -> void:
	var e := SwarmKitEdgePattern.new(); e.margin = 10
	var view := Rect2(0, 0, 100, 100)
	var pts := e.get_positions(200, {"view_rect": view, "rng": RandomNumberGenerator.new()})
	for p in pts:
		check(not view.has_point(p), "edge spawn %s should be outside the view" % p)


func test_weighted_pick() -> void:
	var w := make_world()
	var sp: SwarmKitSpawner = w.spawner
	var a := swarm_def(); var b := swarm_def()
	var entries: Array[SwarmKitSpawnEntry] = [entry(a, 9.0), entry(b, 1.0)]
	var count_a := 0
	for i in 2000:
		if sp._pick(entries) == a:
			count_a += 1
	check(count_a > 1700 and count_a < 1900, "expected ~90%% a, got %d/2000" % count_a)


func test_enemy_elite_hit_and_death() -> void:
	var w := make_world()
	var sp: SwarmKitSpawner = w.spawner
	var elite := SwarmKitEliteModifier.new(); elite.hp_mult = 2.0; elite.speed_mult = 1.5
	var e := sp.spawn_now(node_def(10.0), Vector2(300, 0), elite) as SwarmKitEnemy
	check(e != null, "spawned")
	check(is_equal_approx(e.health.max_hp, 20.0), "elite doubles hp")
	check(is_equal_approx(e.speed, 150.0), "elite speeds up")
	var kills := []
	sp.enemy_killed.connect(func(def, pos, el): kills.append(el))
	e.hit(5.0)
	check(is_equal_approx(e.health.current_hp, 15.0), "hit reduces hp")
	e.hit(100.0)
	await frames(20)
	check(kills.size() == 1 and kills[0] == elite, "enemy_killed fires with the elite")
	check(not e.is_inside_tree(), "dead enemy goes back to the pool")
	check(sp.alive_count() == 0, "alive count back to 0")
	var again := sp.spawn_now(node_def(10.0), Vector2(300, 0)) as SwarmKitEnemy
	check(again == e, "pooled enemy is reused")
	check(is_equal_approx(again.health.current_hp, 10.0) and again.elite == null, "reuse resets stats")


func test_enemy_chases_and_attacks() -> void:
	var w := make_world()
	var d := node_def(); d.damage = 7; d.attack_range = 20
	w.spawner.spawn_now(d, Vector2(60, 0))
	await frames(90)
	var p: FakePlayer = w.player
	check(p.hits >= 1, "node enemy reaches and hits the player")


func test_damage_resolver_hook() -> void:
	SwarmKitDamage.resolver = func(amount, _a, _v): return amount * 0.5
	var w := make_world()
	var e := w.spawner.spawn_now(node_def(10.0), Vector2(300, 0)) as SwarmKitEnemy
	e.hit(4.0)
	check(is_equal_approx(e.health.current_hp, 8.0), "custom resolver halves damage")


func test_pickup_collect_and_merge() -> void:
	var w := make_world()
	var scene: PackedScene = load("res://addons/swarm_kit/pickups/xp_gem.tscn")
	var far: Array[SwarmKitPickup] = []
	for i in 3:
		var pk := scene.instantiate() as SwarmKitPickup
		pk.target = w.target; pk.value = 2; pk.merge_delay_sec = 0.05; pk.magnet_radius = 0
		pk.position = Vector2(400 + i * 5, 400)
		w.world.add_child(pk)
		far.append(pk)
	await frames(10)
	var total := 0
	for pk in far:
		if is_instance_valid(pk) and pk.is_inside_tree():
			total += pk.value
	check(total == 6, "merged value kept, got %d" % total)
	check(SwarmKitPickup.live_count() == 1, "three gems merged into one, got %d" % SwarmKitPickup.live_count())
	for pk in far:
		if is_instance_valid(pk) and pk.is_inside_tree():
			pk.magnet_radius = 10000
	await frames(120)
	var p: FakePlayer = w.player
	check(p.xp == 6, "player collected 6 xp, got %d" % p.xp)


func test_full_schedule() -> void:
	var w := make_world()
	var sp: SwarmKitSpawner = w.spawner
	var boss := node_def(30.0); boss.is_boss = true
	var ring := SwarmKitWaveEvent.new(); ring.at_time_sec = 0.3; ring.count = 8; ring.pattern = SwarmKitRingPattern.new()
	var w1 := SwarmKitWaveDef.new(); w1.duration_sec = 1.0; w1.spawn_rate = 40
	w1.entries = [entry(node_def(5.0)), entry(swarm_def(), 3.0)]; w1.events = [ring]; w1.boss = boss
	var w2 := SwarmKitWaveDef.new(); w2.duration_sec = 0; w2.total_count = 15; w2.spawn_rate = 60
	w2.entries = [entry(swarm_def())]
	var sched := SwarmKitWaveSchedule.new(); sched.waves = [w1, w2]
	sp.schedule = sched
	sp.xp_pickup = load("res://addons/swarm_kit/pickups/xp_gem.tscn")
	var c := {"cleared": 0, "boss": 0, "boss_killed": 0, "done": false, "spawned": 0, "killed": 0}
	sp.wave_cleared.connect(func(_i): c.cleared += 1)
	sp.boss_spawned.connect(func(_e, _d): c.boss += 1)
	sp.boss_killed.connect(func(_d): c.boss_killed += 1)
	sp.all_waves_cleared.connect(func(): c.done = true)
	sp.enemy_spawned.connect(func(_e, _d): c.spawned += 1)
	sp.enemy_killed.connect(func(_d, _p, _e): c.killed += 1)
	sp.start()
	var p: FakePlayer = w.player
	for i in 900:
		if c.done:
			break
		if i % 6 == 0:  # the "player" wipes everything near it
			if w.swarm:
				w.swarm.call(&"damage_circle", p.global_position, 2000.0, 999.0)
			for n in sp.get_children():
				if n is SwarmKitEnemy and n.is_active():
					n.hit(999.0)
		await frames(1)
	check(c.done, "all waves cleared")
	check(c.cleared == 2, "two waves cleared, got %d" % c.cleared)
	check(c.boss == 1 and c.boss_killed == 1, "boss spawned and killed")
	check(c.spawned == c.killed, "every spawn was killed (%d vs %d)" % [c.spawned, c.killed])
	check(c.spawned >= 15 + 8, "ring event and count wave spawned")
	await frames(5)
	check(SwarmKitPickup.live_count() > 0, "xp pickups dropped")
