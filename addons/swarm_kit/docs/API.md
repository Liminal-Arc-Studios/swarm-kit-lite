# Swarm Kit API reference

## Nodes

### SwarmKitSpawner (Node2D)
Runs a `SwarmKitWaveSchedule`.

| Property | Type | Notes |
| --- | --- | --- |
| schedule | SwarmKitWaveSchedule | waves to run |
| target | SwarmKitTarget | what enemies chase |
| pool | SwarmKitPool | created automatically if empty |
| swarm | SwarmKitSwarm | needed for `use_swarm` enemies |
| enemy_parent | Node | where full enemies are added (default: the spawner) |
| autostart | bool | start on ready |
| auto_advance | bool | go to the next wave when one is cleared |
| seed_value | int | 0 = random; set for reproducible runs |
| xp_pickup, gold_pickup | PackedScene | dropped on death when the def has a value |
| pickup_parent | Node | where pickups are added |

Methods: `start(from_wave := 0)`, `stop()`, `pause(on := true)`, `skip_to(index)`,
`spawn_now(def, position, elite = null) -> Node2D`, `alive_count() -> int`, `seconds_left() -> float`.

Wave flow: a timed wave (`duration_sec > 0`) spawns at `spawn_rate x rate_curve(progress)` until the
timer ends. If it has a `boss`, the boss spawns then and the wave ends when the boss dies (spawning
continues meanwhile). A count wave (`duration_sec == 0`) ends once `total_count` have spawned and died.

### SwarmKitEnemy (CharacterBody2D)
| Member | Notes |
| --- | --- |
| def | SwarmKitEnemyDef |
| speed, damage, attack_range, attack_cooldown | runtime stats after scaling and elites |
| health | SwarmKitHealth |
| machine | SwarmKitStateMachine |
| elite | SwarmKitEliteModifier or null |
| `hit(amount, source = null, knockback = Vector2.ZERO) -> float` | returns damage dealt |
| `perform_attack()` | override for ranged / special attacks |
| `despawn()` | return to pool |

Children are optional: missing `SwarmKitHealth` / `SwarmKitStateMachine` nodes are created with the
default states. A `NavigationAgent2D` child is used by Chase when `use_navigation` is on. A
`Sprite2D`/`AnimatedSprite2D`/any CanvasItem named `Visual` is flipped, tinted and scaled.

### SwarmKitStateMachine / SwarmKitState
States are child nodes, addressed by node name. Override `enter()`, `exit()`, `update(delta)`,
`physics_update(delta)`. Set `uses_update = false` in `_init()` if your state only needs physics.
Built-ins: `SwarmKitStateSpawn`, `SwarmKitStateChase`, `SwarmKitStateAttack`, `SwarmKitStateStagger`, `SwarmKitStateDeath`.

### SwarmKitSwarm (Node2D)
| Member | Notes |
| --- | --- |
| target | SwarmKitTarget |
| update_mode | Process (default, variable step, degrades smoothly) or Physics (fixed ticks) |
| simulation_rate | Process mode: updates per second, default 60 (0 = every frame) |
| capacity_per_type | max alive per enemy type (<= 65535) |
| separation_radius / strength / stagger | crowd spacing and its CPU cost |
| recycle_distance | teleport far stragglers back toward the player (0 = off) |
| `spawn(def, position, hp_scale = 1, damage_scale = 1) -> int` | id or -1 when full |
| `query_circle(center, radius) -> PackedInt32Array` | ids in range |
| `damage_one(id, amount)`, `damage_ids(ids, amount)`, `damage_circle(center, radius, amount)` | |
| `get_position_of(id)`, `is_alive(id)`, `alive_count()`, `clear()` | |

### SwarmKitTarget (Node)
`target_node` or `target_group` (default `player`). `get_target()`, `has_target()`, `get_target_position()`.

### SwarmKitPool (Node)
`acquire(scene) -> Node`, `release(node)`, `warm(scene, count)`, `prewarm` dictionary.
Pooled nodes may implement `_on_pool_acquire()` and `_on_pool_release()`.

### SwarmKitPickup (Node2D)
`kind`, `value`, `magnet_radius`, `magnet_speed`, `collect_radius`, `merge_radius`, `merge_delay_sec`.
Static: `SwarmKitPickup.magnet_all()`, `SwarmKitPickup.live_count()`.

### SwarmKitHealth (Node)
`max_hp`, `current_hp`, `take_damage(amount)`, `heal(amount)`, `reset(new_max)`, signals `damaged`, `healed`, `died`.

### SwarmKitDamage (static)
`resolver: Callable(amount, attacker, victim) -> float`, `resolve(...)`, `apply_to(victim, amount, attacker)`.

## Resources

| Resource | Fields |
| --- | --- |
| SwarmKitEnemyDef | id, display_name, scene, use_swarm, swarm_texture, swarm_scale, tint, max_hp, damage, speed, attack_range, attack_cooldown, is_boss, xp_value, gold_value, tags |
| SwarmKitSpawnEntry | enemy, weight |
| SwarmKitEliteModifier | id, hp_mult, damage_mult, speed_mult, cooldown_mult, regen_per_sec, scale_mult, tint, reward_mult |
| SwarmKitWaveEvent | at_time_sec, repeat_every_sec, pattern, count, entries |
| SwarmKitWaveDef | display_name, duration_sec, total_count, spawn_rate, rate_curve, max_alive, pattern, entries, events, elite_chance, elite_modifiers, boss, boss_pattern, hp_scale, damage_scale |
| SwarmKitWaveSchedule | waves, loop_last, per_loop_hp_scale, per_loop_damage_scale, per_loop_rate_scale, break_between_waves_sec |
| SwarmKitSpawnPattern | base class: override `get_positions(count, context)` |
| SwarmKitEdgePattern / SwarmKitRingPattern / SwarmKitBurstPattern / SwarmKitMarkerPattern | margin / radius / spread / group |
