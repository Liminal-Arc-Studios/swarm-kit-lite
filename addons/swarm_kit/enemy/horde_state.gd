class_name SwarmKitState
extends Node
## Base class for enemy states. Add states as children of a SwarmKitStateMachine;
## the first child is the starting state.

var enemy: SwarmKitEnemy
var machine: SwarmKitStateMachine
## Whether update() needs calling every frame. Built-in states that only
## move in physics_update() turn this off to save time with big hordes.
var uses_update: bool = true


func enter() -> void:
	pass


func exit() -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass
