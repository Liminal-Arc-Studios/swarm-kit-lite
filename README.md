# Swarm Kit Lite for Godot 4

![Swarm Kit Lite demo arena](screenshots/02_arena_wave3_horde.png)

Free (MIT) wave spawning and enemy toolkit for horde and survivor-style games, by Liminal Arc Studios.

- **Data-driven waves** designed in the Inspector: spawn tables, rate curves, timed events, elites and bosses.
- **Pooled enemies** with a real state machine: Spawn, Chase, Attack, Stagger, Death. Add your own states by extending `SwarmKitState`.
- **Spawn patterns**: ring, edge, burst and marker.
- **XP and gold pickups**, a single damage hook for armor or crits, and a playable demo arena.
- No autoloads, no dependencies, pure GDScript. Requires **Godot 4.6** or newer.

## Install

**From the Asset Library:** in the Godot editor open the AssetLib tab, search for "Swarm Kit Lite", download and install.

**Manually:** copy `addons/swarm_kit/` into your project's `addons/` folder.

Then open Project > Project Settings > Plugins and enable **Swarm Kit Lite**. Play `addons/swarm_kit/demo/demo_arena.tscn` (F6) to try the demo: WASD to move, your aura attacks automatically.

Setup steps, signals and the API reference are in [`addons/swarm_kit/README.md`](addons/swarm_kit/README.md) and [`addons/swarm_kit/docs/API.md`](addons/swarm_kit/docs/API.md).

## Want thousands of enemies?

The full **Swarm Kit** adds swarm mode, which keeps thousands of enemies on screen without a node each, plus a benchmark scene. It is a drop-in replacement for this folder: [liminalarc.itch.io/swarm-kit](https://liminalarc.itch.io/swarm-kit)

## Screenshots

![Boss wave](screenshots/01_arena_wave4_bone_lich.png)
![Wave resource in the Inspector](screenshots/04_inspector_wave_resource.png)

## License

MIT, see [LICENSE](LICENSE).
