# Swarm Kit Lite for Godot 4

> **This is Swarm Kit Lite** (free, MIT). It includes the wave spawner, pooling,
> enemy state machine, pickups and the demo. **Swarm Kit (full)** adds swarm mode
> for thousands of enemies on screen, plus the benchmark scene. Upgrading is a
> drop-in replacement of this folder.

**By Liminal Arc Studios.** Data-driven waves, pooled enemies with a state machine,
and a swarm mode that keeps thousands of enemies on screen.

- Design waves in the Inspector: spawn tables, rate curves, timed events, elites, bosses.
- `SwarmKitSwarm` runs fodder enemies without a node each: 3,000 chasing, separating,
  contact-damaging enemies at 110+ FPS on a laptop (i7-13700H, RTX 4050), measured
  in the editor. Under heavier load it slows down smoothly instead of collapsing.
- Full enemies (`SwarmKitEnemy`) get a real state machine: Spawn, Chase, Attack, Stagger, Death.
  Add your own states by extending `SwarmKitState`.
- Everything is pooled. No autoloads. No dependencies. Pure GDScript.

Requires **Godot 4.6** or newer.

## Install

1. Copy `addons/swarm_kit/` into your project's `addons/` folder.
2. Project > Project Settings > Plugins: enable **Swarm Kit**.
3. Open `addons/swarm_kit/demo/demo_arena.tscn` and press F6 to play the demo
   (WASD to move, your aura attacks automatically).

## Five-minute setup

1. **Your player** needs two optional methods:
   ```gdscript
   func take_hit(amount: float, source: Object) -> void   # enemies call this
   func collect_pickup(kind: StringName, value: int) -> void   # XP / gold call this
   ```
   Put the player in the group `player` (or point `SwarmKitTarget.target_node` at it).
2. **Add nodes** to your level scene:
   - `SwarmKitTarget` - tracks the player once per frame for the whole horde.
   - `SwarmKitSwarm` - set its `target`. Only needed for swarm enemies.
   - `SwarmKitSpawner` - set `schedule`, `target`, `swarm`, and optionally
     `enemy_parent`, `xp_pickup`, `gold_pickup`.
3. **Make enemies**: right-click in the FileSystem > New Resource > `SwarmKitEnemyDef`.
   - Swarm fodder: tick `use_swarm` and set `swarm_texture`.
   - Full enemy: set `scene` to a scene whose root uses `horde_enemy.gd`
     (duplicate `demo/basic_enemy.tscn` to start). Add a `Sprite2D` named `Visual`
     to get flipping and tinting for free.
4. **Make waves**: New Resource > `SwarmKitWaveSchedule`, add `SwarmKitWaveDef`s, and add
   `SwarmKitSpawnEntry`s (enemy + weight) to each wave.
5. Call `$SwarmKitSpawner.start()` or tick `autostart`.

## Hitting enemies from your weapons

```gdscript
# Full enemies (SwarmKitEnemy): call hit() from your projectile or hitbox.
body.hit(damage, self, knockback_vector)

# Swarm enemies have no nodes: ask the swarm what is in range.
swarm.damage_circle(global_position, radius, damage, self)
var ids := swarm.query_circle(global_position, radius)
swarm.damage_ids(ids, damage, self)
```

## Custom damage rules

All kit damage goes through one hook, so armor, crits or resistances live in one place:

```gdscript
SwarmKitDamage.resolver = func(amount, attacker, victim):
    var armor: float = victim.get("armor") if victim.get("armor") != null else 0.0
    return maxf(amount - armor, 1.0)
```

## Signals you will use

| Node | Signal |
| --- | --- |
| SwarmKitSpawner | `wave_started(index, wave)`, `wave_time_tick(seconds_left)`, `wave_cleared(index)`, `all_waves_cleared`, `enemy_spawned(enemy, def)`, `enemy_killed(def, position, elite)`, `boss_spawned(enemy, def)`, `boss_killed(def)` |
| SwarmKitEnemy | `died(enemy)`, `hit_taken(amount, source)` |
| SwarmKitSwarm | `swarm_enemy_killed(def, position)` |
| SwarmKitPickup | `collected(kind, value, by)` |

Full reference: `docs/API.md`.

## Performance tips

- Use swarm mode for anything that only needs to chase and touch.
- Keep `SwarmKitStateChase.use_navigation` off unless the enemy must path around walls.
- Set `SwarmKitWaveDef.max_alive` as a safety cap on low-end targets.
- Run `demo/benchmark.tscn` on your target hardware.

## Tests

From the project folder: `godot --headless -s addons/swarm_kit/tests/run_tests.gd`
