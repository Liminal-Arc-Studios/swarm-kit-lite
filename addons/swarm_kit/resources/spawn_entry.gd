class_name SwarmKitSpawnEntry
extends Resource
## One weighted choice in a wave's spawn table.

@export var enemy: SwarmKitEnemyDef
@export_range(0.0, 100.0, 0.01) var weight: float = 1.0
