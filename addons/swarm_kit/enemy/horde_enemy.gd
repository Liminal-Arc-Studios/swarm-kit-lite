@icon("res://addons/swarm_kit/icons/swarm_kit.svg")
class_name SwarmKitEnemy
extends CharacterBody2D
## A full enemy: physics body, health, and a state machine.
## Works with no children at all: missing SwarmKitHealth / SwarmKitStateMachine
## nodes are created with the default states (Spawn, Chase, Attack, Stagger, Death).
## Add a Sprite2D or AnimatedSprite2D named "Visual" to have it flipped and tinted.

signal died(enemy: SwarmKitEnemy)
signal hit_taken(amount: float, source: Object)

@export var def: SwarmKitEnemyDef

## Set by the spawner (or by you, when placing enemies by hand).
var target: SwarmKitTarget
var spawner: Node
var elite: SwarmKitEliteModifier
var hp_scale: float = 1.0
var damage_scale: float = 1.0

# Runtime stats, copied from def and modified by scaling and elites.
var speed: float = 100.0
var damage: float = 5.0
var attack_range: float = 24.0
var attack_cooldown: float = 1.0
var regen_per_sec: float = 0.0

var health: SwarmKitHealth
var machine: SwarmKitStateMachine
var nav_agent: NavigationAgent2D
var visual: CanvasItem

var _active: bool = false
var _base_scale: Vector2 = Vector2.ONE
var _base_modulate: Color = Color.WHITE
var _collision_layer: int
var _collision_mask: int


func _ready() -> void:
	health = _find_child_of_type(SwarmKitHealth) as SwarmKitHealth
	if health == null:
		health = SwarmKitHealth.new()
		health.name = &"Health"
		add_child(health)
	machine = _find_child_of_type(SwarmKitStateMachine) as SwarmKitStateMachine
	if machine == null:
		machine = _build_default_machine()
		add_child(machine)
	nav_agent = _find_child_of_type(NavigationAgent2D) as NavigationAgent2D
	visual = get_node_or_null(^"Visual") as CanvasItem
	if visual:
		_base_scale = (visual as Node2D).scale if visual is Node2D else Vector2.ONE
		_base_modulate = visual.modulate
	_collision_layer = collision_layer
	_collision_mask = collision_mask
	health.died.connect(_on_health_died)
	set_physics_process(false)  # only needed for elite regen
	machine.setup(self)
	if def and not _active:
		setup(def)


## Prepares the enemy for (re)use. Call after it is in the tree.
func setup(p_def: SwarmKitEnemyDef, p_hp_scale := 1.0, p_damage_scale := 1.0, p_elite: SwarmKitEliteModifier = null) -> void:
	def = p_def
	hp_scale = p_hp_scale
	damage_scale = p_damage_scale
	elite = null
	speed = def.speed
	damage = def.damage * damage_scale
	attack_range = def.attack_range
	attack_cooldown = def.attack_cooldown
	regen_per_sec = 0.0
	set_physics_process(false)
	health.reset(def.max_hp * hp_scale)
	modulate = Color.WHITE
	if visual:
		visual.modulate = _base_modulate * def.tint
		if visual is Node2D:
			(visual as Node2D).scale = _base_scale
	set_collision_enabled(true)
	velocity = Vector2.ZERO
	_active = true
	if p_elite:
		apply_elite(p_elite)
	machine.reset()


func apply_elite(mod: SwarmKitEliteModifier) -> void:
	elite = mod
	speed *= mod.speed_mult
	damage *= mod.damage_mult
	attack_cooldown *= mod.cooldown_mult
	regen_per_sec = mod.regen_per_sec
	set_physics_process(regen_per_sec > 0.0)
	health.reset(health.max_hp * mod.hp_mult)
	if visual:
		visual.modulate *= mod.tint
		if visual is Node2D:
			(visual as Node2D).scale = _base_scale * mod.scale_mult


func _physics_process(delta: float) -> void:
	if regen_per_sec > 0.0 and _active:
		health.heal(regen_per_sec * delta)


## Deal damage to this enemy. Knockback enters the "Stagger" state if present.
func hit(amount: float, source: Object = null, knockback := Vector2.ZERO) -> float:
	if not _active or health.is_dead():
		return 0.0
	var dealt := health.take_damage(SwarmKitDamage.resolve(amount, source, self))
	hit_taken.emit(dealt, source)
	if not health.is_dead() and knockback != Vector2.ZERO and machine.has_state(&"Stagger"):
		var st := machine.get_state(&"Stagger") as SwarmKitStateStagger
		if st:
			st.knockback = knockback
		machine.transition_to(&"Stagger")
	return dealt


## Called by the Attack state. Override for ranged or special attacks.
func perform_attack() -> void:
	if target:
		SwarmKitDamage.apply_to(target.get_target(), damage, self)


func face(dir_x: float) -> void:
	if visual and dir_x != 0.0:
		if visual is Sprite2D:
			(visual as Sprite2D).flip_h = dir_x < 0.0
		elif visual is AnimatedSprite2D:
			(visual as AnimatedSprite2D).flip_h = dir_x < 0.0


func set_collision_enabled(on: bool) -> void:
	collision_layer = _collision_layer if on else 0
	collision_mask = _collision_mask if on else 0


func is_active() -> bool:
	return _active


## Called by the Death state once. Emits died; the spawner handles rewards.
func notify_died() -> void:
	died.emit(self)


## Leave play: back to the spawner's pool if there is one, otherwise freed.
func despawn() -> void:
	if not _active:
		return
	_active = false
	regen_per_sec = 0.0
	if spawner and spawner.has_method(&"_release_enemy"):
		spawner._release_enemy(self)
	else:
		queue_free()


func _on_health_died() -> void:
	# Deferred: death may happen inside a physics callback.
	machine.transition_to.call_deferred(&"Death")


func _find_child_of_type(type: Variant) -> Node:
	for c in get_children():
		if is_instance_of(c, type):
			return c
	return null


func _build_default_machine() -> SwarmKitStateMachine:
	var m := SwarmKitStateMachine.new()
	m.name = &"StateMachine"
	var states := {
		&"Spawn": SwarmKitStateSpawn, &"Chase": SwarmKitStateChase, &"Attack": SwarmKitStateAttack,
		&"Stagger": SwarmKitStateStagger, &"Death": SwarmKitStateDeath,
	}
	for n in states:
		var s: SwarmKitState = states[n].new()
		s.name = n
		m.add_child(s)
	return m
