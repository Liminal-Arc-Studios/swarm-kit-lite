@icon("res://addons/swarm_kit/icons/swarm_kit.svg")
class_name SwarmKitEnemyDef
extends Resource
## Static data for one enemy type. Shared by every enemy of that type,
## so runtime changes (elites, scaling) are applied to the enemy, never here.

@export var id: StringName = &""
@export var display_name: String = ""

@export_group("Spawning")
## Scene used for full enemies. Its root should extend SwarmKitEnemy.
## Swarm types also use it as a fallback when the spawner has no SwarmKitSwarm.
@export var scene: PackedScene
## When true and the spawner has a SwarmKitSwarm, this type is simulated as
## lightweight swarm fodder instead of a node per enemy.
@export var use_swarm: bool = false
## Texture drawn for swarm agents of this type.
@export var swarm_texture: Texture2D
@export var swarm_scale: float = 1.0
@export var tint: Color = Color.WHITE

@export_group("Stats")
@export var max_hp: float = 10.0
@export var damage: float = 5.0
@export var speed: float = 100.0
@export var attack_range: float = 24.0
@export var attack_cooldown: float = 1.0
@export var is_boss: bool = false

@export_group("Rewards")
@export var xp_value: int = 1
@export var gold_value: int = 0

@export_group("Tags")
## Free-form tags for your own game logic, e.g. "swarm", "brute", "ranged".
@export var tags: PackedStringArray = PackedStringArray()
