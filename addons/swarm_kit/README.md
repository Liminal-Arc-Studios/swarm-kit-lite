# Swarm Kit Lite for Godot 4

**By Liminal Arc Studios.** Free (MIT) data-driven waves, pooled enemies with a state machine,
spawn patterns and pickups for horde and survivor-style games.

- Design waves in the Inspector: spawn tables, rate curves, timed events, elites, bosses.
- Enemies (`SwarmKitEnemy`) get a real state machine: Spawn, Chase, Attack, Stagger, Death.
  Add your own states by extending `SwarmKitState`.
- Ring, edge, burst and marker spawn patterns.
- XP and gold pickups that magnet to the player and merge when crowded.
- Everything is pooled. No autoloads. No dependencies. Pure GDScript.

Requires **Godot 4.6** or newer.

> **Upgrading:** the full Swarm Kit (https://liminalarc.itch.io/swarm-kit) adds a node-free
> mode for very large hordes. It is a drop-in replacement for this folder, so your waves
> and enemies keep working.

## Install

1. Copy `addons/swarm_kit/` into your project's `addons/` folder.
2. Project > Project Settings > Plugins: enable **Swarm Kit Lite**.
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
   - `SwarmKitSpawner` - set `schedule` and `target`, and optionally
     `enemy_parent`, `xp_pickup`, `gold_pickup`.
3. **Make enemies**: right-click in the FileSystem > New Resource > `SwarmKitEnemyDef`.
   Set `scene` to a scene whose root uses `horde_enemy.gd`
   (duplicate `demo/basic_enemy.tscn` to start). Add a `Sprite2D` named `Visual`
   to get flipping and tinting for free.
4. **Make waves**: New Resource > `SwarmKitWaveSchedule`, add `SwarmKitWaveDef`s, and add
   `SwarmKitSpawnEntry`s (enemy + weight) to each wave.
5. Call `$SwarmKitSpawner.start()` or tick `autostart`.

The `use_swarm` and `swarm_*` fields on `SwarmKitEnemyDef` are only used by the full version.
In Lite those enemies spawn from their `scene` like any other enemy.

## Hitting enemies from your weapons

```gdscript
# Call hit() from your projectile or hitbox.
body.hit(damage, self, knockback_vector)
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
| SwarmKitPickup | `collected(kind, value, by)` |

Full reference: `docs/API.md`.

## Performance tips

- Keep `SwarmKitStateChase.use_navigation` off unless the enemy must path around walls.
- Set `SwarmKitWaveDef.max_alive` as a safety cap on low-end targets.
- Pre-warm the pool (`SwarmKitPool.prewarm`) for enemy scenes you spawn in large numbers.

## Tests

From the project folder: `godot --headless -s addons/swarm_kit/tests/run_tests.gd`
