extends CharacterBody2D
## Demo player: WASD / arrow keys to move. Auto-attacks with a pulsing aura
## that damages swarm and node enemies around it, with knockback.

signal hp_changed(hp: float, max_hp: float)
signal xp_changed(xp: int)
signal gold_changed(gold: int)
signal died

@export var speed: float = 180.0
@export var max_hp: float = 100.0
@export var aura_radius: float = 70.0
@export var aura_damage: float = 4.0
@export var aura_interval: float = 0.4
## God mode for testing and benchmarking. Toggle in game with G.
@export var invulnerable: bool = false
## SwarmKitSwarm in the full version; leave empty in Swarm Kit Lite.
@export var swarm: Node2D
@export var spawner: SwarmKitSpawner

var hp: float
var xp: int = 0
var gold: int = 0
var _cooldown: float = 0.0
var _pulse: float = 0.0
var _iframes: float = 0.0


func _ready() -> void:
	hp = max_hp
	add_to_group("player")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_G:
		invulnerable = not invulnerable


func _physics_process(delta: float) -> void:
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if Input.is_physical_key_pressed(KEY_A): dir.x -= 1
	if Input.is_physical_key_pressed(KEY_D): dir.x += 1
	if Input.is_physical_key_pressed(KEY_W): dir.y -= 1
	if Input.is_physical_key_pressed(KEY_S): dir.y += 1
	velocity = dir.limit_length(1.0) * speed
	move_and_slide()
	_iframes -= delta
	_cooldown -= delta
	if _cooldown <= 0.0:
		_cooldown = aura_interval
		_attack()
	_pulse = maxf(_pulse - delta * 3.0, 0.0)
	queue_redraw()


func _attack() -> void:
	_pulse = 1.0
	if swarm:
		swarm.call(&"damage_circle", global_position, aura_radius, aura_damage, self)
	if spawner:
		var parent := spawner.enemy_parent if spawner.enemy_parent else spawner
		for e in parent.get_children():
			if e is SwarmKitEnemy and e.is_active():
				var d: Vector2 = e.global_position - global_position
				if d.length() <= aura_radius + 8.0:
					e.hit(aura_damage, self, d.normalized() * 220.0)


## Called by enemies through SwarmKitDamage.apply_to().
func take_hit(amount: float, _source: Object) -> void:
	if invulnerable or _iframes > 0.0 or hp <= 0.0:
		return
	_iframes = 0.15
	hp = maxf(hp - amount, 0.0)
	hp_changed.emit(hp, max_hp)
	if hp <= 0.0:
		died.emit()


## Called by SwarmKitPickup on collection.
func collect_pickup(kind: StringName, value: int) -> void:
	if kind == &"xp":
		xp += value
		xp_changed.emit(xp)
	elif kind == &"gold":
		gold += value
		gold_changed.emit(gold)


func _draw() -> void:
	draw_circle(Vector2.ZERO, aura_radius, Color(0.5, 0.8, 1.0, 0.06 + 0.12 * _pulse))
	draw_arc(Vector2.ZERO, aura_radius, 0, TAU, 48, Color(0.6, 0.9, 1.0, 0.25 + 0.5 * _pulse), 2.0)
	if invulnerable:
		draw_circle(Vector2.ZERO, 14.0, Color(1.0, 0.85, 0.2, 0.35))
	draw_rect(Rect2(-7, -9, 14, 18), Color(0.95, 0.9, 0.75))
	draw_rect(Rect2(-7, -9, 14, 5), Color(0.3, 0.55, 0.95))
