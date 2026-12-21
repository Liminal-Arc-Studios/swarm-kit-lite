@icon("res://addons/swarm_kit/icons/swarm_kit.svg")
class_name SwarmKitWaveDef
extends Resource
## One wave: how long it lasts, what spawns, how fast, and what happens at the end.

@export var display_name: String = ""

@export_group("Timing")
## Wave length in seconds. 0 = the wave ends once total_count enemies
## have spawned and all of them are dead.
@export var duration_sec: float = 60.0
## Only used when duration_sec is 0.
@export var total_count: int = 50

@export_group("Spawning")
## Spawns per second at the start of the wave.
@export var spawn_rate: float = 2.0
## Optional multiplier on spawn_rate over the wave (x = 0..1 of the wave).
@export var rate_curve: Curve
## Hard cap on enemies alive at once from this spawner. 0 = no cap.
@export var max_alive: int = 0
## Where regular spawns appear. Empty = SwarmKitEdgePattern.
@export var pattern: SwarmKitSpawnPattern
@export var entries: Array[SwarmKitSpawnEntry] = []
@export var events: Array[SwarmKitWaveEvent] = []

@export_group("Elites")
@export_range(0.0, 1.0, 0.001) var elite_chance: float = 0.0
@export var elite_modifiers: Array[SwarmKitEliteModifier] = []

@export_group("Boss")
## Spawned when the timer runs out. The wave then ends when the boss dies,
## while regular spawning continues.
@export var boss: SwarmKitEnemyDef
@export var boss_pattern: SwarmKitSpawnPattern

@export_group("Scaling")
@export var hp_scale: float = 1.0
@export var damage_scale: float = 1.0
