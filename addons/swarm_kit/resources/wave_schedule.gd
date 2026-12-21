@icon("res://addons/swarm_kit/icons/swarm_kit.svg")
class_name SwarmKitWaveSchedule
extends Resource
## An ordered list of waves, with optional endless looping.

@export var waves: Array[SwarmKitWaveDef] = []
## After the last wave, keep repeating it with growing difficulty.
@export var loop_last: bool = false
## Multipliers applied once per extra loop (compounding).
@export var per_loop_hp_scale: float = 1.12
@export var per_loop_damage_scale: float = 1.08
@export var per_loop_rate_scale: float = 1.08
## Seconds of calm between waves when the spawner auto-advances.
@export var break_between_waves_sec: float = 0.0


func wave_count() -> int:
	return waves.size()


## Returns the wave for an index, or null when the schedule is finished.
func get_wave(index: int) -> SwarmKitWaveDef:
	if waves.is_empty():
		return null
	if index < waves.size():
		return waves[index]
	return waves[-1] if loop_last else null


## Number of compounding loops past the end of the list (0 for listed waves).
func loops_for(index: int) -> int:
	return maxi(index - (waves.size() - 1), 0) if loop_last else 0
