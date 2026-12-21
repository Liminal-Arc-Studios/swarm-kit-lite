class_name SwarmKitWaveEvent
extends Resource
## A one-off burst inside a wave, e.g. a ring of enemies around the player at 2:00.

@export var at_time_sec: float = 60.0
## Repeat every N seconds after the first trigger. 0 = only once.
@export var repeat_every_sec: float = 0.0
@export var pattern: SwarmKitSpawnPattern
@export var count: int = 12
## Spawn table for this event. Empty = use the wave's table.
@export var entries: Array[SwarmKitSpawnEntry] = []
