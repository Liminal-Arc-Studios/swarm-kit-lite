class_name SwarmKitEliteModifier
extends Resource
## A modifier rolled onto full (non-swarm) enemies at spawn time.

@export var id: StringName = &"elite"
@export var hp_mult: float = 1.0
@export var damage_mult: float = 1.0
@export var speed_mult: float = 1.0
@export var cooldown_mult: float = 1.0
## Hit points regenerated per second.
@export var regen_per_sec: float = 0.0
@export var scale_mult: float = 1.3
@export var tint: Color = Color(1.3, 1.3, 1.3)
@export var reward_mult: float = 2.0
