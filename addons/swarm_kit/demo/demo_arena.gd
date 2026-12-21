extends Node2D
## Demo arena wiring: HUD updates from SwarmKitSpawner signals, restart on death.

@onready var spawner: SwarmKitSpawner = $SwarmKitSpawner
@onready var swarm: Node2D = get_node_or_null(^"SwarmKitSwarm")
@onready var player = $Player
@onready var hud: Label = $HUD/Label
@onready var banner: Label = $HUD/Banner

var _kills: int = 0
var _time_left: int = 0
var _banner_t: float = 0.0


func _ready() -> void:
	spawner.wave_started.connect(_on_wave_started)
	spawner.wave_time_tick.connect(func(s): _time_left = s)
	spawner.enemy_killed.connect(func(_d, _p, _e): _kills += 1)
	spawner.boss_spawned.connect(func(_e, _d): _show("A boss approaches!"))
	spawner.wave_cleared.connect(func(i): _show("Wave %d cleared" % (i + 1)))
	spawner.all_waves_cleared.connect(func(): _show("You survived! Press R to play again"))
	player.died.connect(_on_player_died)
	spawner.start()


func _on_wave_started(index: int, wave: SwarmKitWaveDef) -> void:
	_show("Wave %d: %s" % [index + 1, wave.display_name])


func _on_player_died() -> void:
	spawner.stop()
	get_tree().paused = true
	_show("You fell. Press R to restart")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.physical_keycode == KEY_R:
		get_tree().paused = false
		get_tree().reload_current_scene()


func _process(delta: float) -> void:
	_banner_t -= delta
	banner.visible = _banner_t > 0.0 or get_tree().paused
	hud.text = "Wave %d   Time %d:%02d   Enemies %d   Kills %d\nHP %d%s   XP %d   Gold %d   FPS %d\n[G] god mode" % [
		spawner.wave_index + 1, _time_left / 60, _time_left % 60, spawner.alive_count(), _kills,
		player.hp, " (GOD MODE)" if player.invulnerable else "", player.xp, player.gold, Engine.get_frames_per_second()]


func _show(text: String) -> void:
	banner.text = text
	_banner_t = 3.0
