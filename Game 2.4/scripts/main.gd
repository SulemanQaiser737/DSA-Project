extends Node2D
## Owns the level actors and advances the camera only toward the right edge.

const LEVEL_WIDTH: float = 5248.0
const VIEW_WIDTH: float = 1280.0
const SOLDIER_SCENE: PackedScene = preload("res://scenes/soldier.tscn")
const CHARGER_SCENE: PackedScene = preload("res://scenes/charger.tscn")
const TURRET_SCENE: PackedScene = preload("res://scenes/turret.tscn")
const CHECKPOINT_SCENE: PackedScene = preload("res://scenes/checkpoint.tscn")
const PICKUP_SCENE: PackedScene = preload("res://scenes/pickup.tscn")
const CRATE_SCENE: PackedScene = preload("res://scenes/crate.tscn")
const TANK_SCENE: PackedScene = preload("res://scenes/tank.tscn")
const POW_SCENE: PackedScene = preload("res://scenes/pow.tscn")
const BOSS_SCENE: PackedScene = preload("res://scenes/boss.tscn")
const PAUSE_MENU_SCENE: PackedScene = preload("res://ui/pause_menu.tscn")
const RESULT_SCREEN_SCENE: PackedScene = preload("res://ui/result_screen.tscn")
const SAVE_DATA = preload("res://scripts/save_data.gd")

@onready var player: Player = $Player
@onready var camera: Camera2D = $Camera2D
@onready var status: Label = $HUD/Status
@onready var vitals: Label = $HUD/Vitals
@onready var inventory: Label = $HUD/Inventory
@onready var boss_hud: Control = $HUD/BossHUD
@onready var boss_health_bar: ProgressBar = $HUD/BossHUD/BossHealth
@onready var boss_phase_label: Label = $HUD/BossHUD/BossPhase

var checkpoint_label: String = "START"
var boss: EndBoss
var pause_overlay: Control
var result_open: bool = false
var _shake_strength: float = 0.0
var _shake_time_left: float = 0.0
var _shake_duration: float = 0.0


func _ready() -> void:
	AudioManager.play_music("level")
	player.state_changed.connect(_on_player_state_changed)
	player.health_changed.connect(_on_player_health_changed)
	player.lives_changed.connect(_on_player_lives_changed)
	player.checkpoint_changed.connect(_on_checkpoint_changed)
	player.inventory_changed.connect(_on_player_inventory_changed)
	player.vehicle_changed.connect(_on_player_vehicle_changed)
	player.game_over.connect(_on_game_over)
	_on_player_state_changed("IDLE")
	_on_player_health_changed(player.health, player.max_health)
	_on_player_lives_changed(player.lives)
	_on_player_inventory_changed(player.current_weapon, player.ammo, player.grenade_count, player.score, player.unlocked_weapons)
	_spawn_checkpoints()
	_spawn_enemies()
	_spawn_items_and_crates()
	_spawn_vehicle_and_pows()
	_spawn_boss()


func _process(_delta: float) -> void:
	# The camera target only moves right, even if the player turns back.
	var next_x: float = maxf(camera.global_position.x, player.global_position.x)
	camera.global_position.x = clampf(next_x, VIEW_WIDTH * 0.5, LEVEL_WIDTH - VIEW_WIDTH * 0.5)
	_update_camera_shake(_delta)
	if player.global_position.y > 900.0:
		player.force_death()


func request_camera_shake(strength: float, duration: float = 0.2) -> void:
	_shake_strength = maxf(_shake_strength, strength)
	_shake_duration = maxf(_shake_duration, duration)
	_shake_time_left = maxf(_shake_time_left, duration)


func _update_camera_shake(delta: float) -> void:
	if _shake_time_left <= 0.0:
		camera.offset = Vector2.ZERO
		return
	_shake_time_left = maxf(0.0, _shake_time_left - delta)
	var fade: float = _shake_time_left / maxf(_shake_duration, 0.001)
	var amplitude: float = _shake_strength * fade
	camera.offset = Vector2(randf_range(-amplitude, amplitude), randf_range(-amplitude, amplitude))
func _unhandled_input(event: InputEvent) -> void:
	if result_open or (pause_overlay != null and is_instance_valid(pause_overlay)):
		return
	if event.is_action_pressed("pause"):
		pause_overlay = PAUSE_MENU_SCENE.instantiate() as Control
		add_child(pause_overlay)
		get_tree().paused = true
		get_viewport().set_input_as_handled()


func _on_player_state_changed(new_state: String) -> void:
	status.text = "STATE: %s" % new_state


func _spawn_checkpoints() -> void:
	for checkpoint_x in [1536.0, 2560.0, 3520.0, 4480.0]:
		var checkpoint := CHECKPOINT_SCENE.instantiate() as Checkpoint
		checkpoint.global_position = Vector2(checkpoint_x, 608.0)
		add_child(checkpoint)
		checkpoint.activated.connect(_on_checkpoint_activated)


func _spawn_enemies() -> void:
	_spawn_soldier(1100.0, 1000.0, 1480.0)
	_spawn_enemy(CHARGER_SCENE, Vector2(1830.0, 608.0))
	_spawn_enemy(TURRET_SCENE, Vector2(2560.0, 480.0))
	_spawn_soldier(3150.0, 2890.0, 3430.0)
	_spawn_enemy(CHARGER_SCENE, Vector2(3970.0, 608.0))
	_spawn_enemy(TURRET_SCENE, Vector2(4200.0, 448.0))
	_spawn_soldier(4810.0, 4640.0, 5050.0)


func _spawn_items_and_crates() -> void:
	_spawn_pickup("health", 1, Vector2(700.0, 608.0))
	_spawn_pickup("machine_gun", 100, Vector2(770.0, 608.0))
	_spawn_pickup("grenade", 2, Vector2(1210.0, 608.0))
	_spawn_pickup("shotgun", 20, Vector2(2280.0, 608.0))
	_spawn_pickup("score", 1000, Vector2(3400.0, 608.0))
	_spawn_pickup("flamethrower", 120, Vector2(3830.0, 608.0))
	_spawn_pickup("health", 1, Vector2(4550.0, 608.0))
	_spawn_crate(Vector2(1430.0, 608.0))
	_spawn_crate(Vector2(2960.0, 608.0))
	_spawn_crate(Vector2(4130.0, 608.0))


func _spawn_pickup(pickup_type: String, amount: int, world_position: Vector2) -> void:
	var pickup := PICKUP_SCENE.instantiate() as Pickup
	pickup.pickup_type = pickup_type
	pickup.amount = amount
	pickup.global_position = world_position
	add_child(pickup)


func _spawn_crate(world_position: Vector2) -> void:
	var crate := CRATE_SCENE.instantiate() as DestructibleCrate
	crate.global_position = world_position
	add_child(crate)


func _spawn_vehicle_and_pows() -> void:
	var tank := TANK_SCENE.instantiate() as RideableTank
	tank.global_position = Vector2(1700.0, 608.0)
	add_child(tank)
	_spawn_pow(Vector2(1280.0, 608.0), "grenade", 2)
	_spawn_pow(Vector2(2470.0, 608.0), "score", 750)
	_spawn_pow(Vector2(3300.0, 608.0), "health", 1)
	_spawn_pow(Vector2(4600.0, 608.0), "score", 1250)


func _spawn_pow(world_position: Vector2, reward_type: String, reward_amount: int) -> void:
	var prisoner := POW_SCENE.instantiate() as RescuablePOW
	prisoner.reward_type = reward_type
	prisoner.reward_amount = reward_amount
	prisoner.global_position = world_position
	add_child(prisoner)


func _spawn_soldier(x: float, left_bound: float, right_bound: float) -> void:
	var soldier := SOLDIER_SCENE.instantiate() as Enemy
	soldier.call("set_patrol_bounds", left_bound, right_bound)
	soldier.global_position = Vector2(x, 608.0)
	soldier.died.connect(_on_enemy_died)
	add_child(soldier)


func _spawn_enemy(scene: PackedScene, world_position: Vector2) -> void:
	var enemy := scene.instantiate() as Enemy
	enemy.global_position = world_position
	enemy.died.connect(_on_enemy_died)
	add_child(enemy)


func _spawn_boss() -> void:
	boss = BOSS_SCENE.instantiate() as EndBoss
	boss.global_position = Vector2(4980.0, 608.0)
	boss.health_changed.connect(_on_boss_health_changed)
	boss.boss_awakened.connect(_on_boss_awakened)
	boss.phase_changed.connect(_on_boss_phase_changed)
	boss.boss_defeated.connect(_on_boss_defeated)
	add_child(boss)
	_on_boss_health_changed(boss.health, boss.max_health)


func _on_player_health_changed(current: int, maximum: int) -> void:
	_update_vitals(current, maximum, player.lives)


func _on_player_lives_changed(current: int) -> void:
	_update_vitals(player.health, player.max_health, current)


func _on_checkpoint_activated(checkpoint: Node2D) -> void:
	player.activate_checkpoint(checkpoint.global_position)


func _on_checkpoint_changed(checkpoint_world_position: Vector2) -> void:
	checkpoint_label = str(roundi(checkpoint_world_position.x))
	_update_vitals(player.health, player.max_health, player.lives)


func _on_player_inventory_changed(weapon: String, weapon_ammo: int, grenades: int, current_score: int, weapon_slots: Array) -> void:
	var displayed_slots := PackedStringArray()
	for slot_index in range(Player.WEAPON_SLOT_COUNT):
		if slot_index >= weapon_slots.size():
			displayed_slots.append("%d LOCKED" % (slot_index + 1))
			continue
		var slot_weapon: String = weapon_slots[slot_index]
		var slot_ammo: String = "∞" if slot_weapon == "pistol" else str(int(player.ammo_by_weapon.get(slot_weapon, 0)))
		if slot_weapon == weapon:
			displayed_slots.append("*%d %s %s*" % [slot_index + 1, slot_weapon.to_upper(), slot_ammo])
		else:
			displayed_slots.append("%d %s %s" % [slot_index + 1, slot_weapon.to_upper(), slot_ammo])
	inventory.text = "%s   G %d   SCORE %d" % ["  |  ".join(displayed_slots), grenades, current_score]


func _on_player_vehicle_changed(is_riding: bool, vehicle_health: int, vehicle_max_health: int) -> void:
	if is_riding:
		inventory.text = "TANK ARMOR %d/%d   MACHINE GUN J   CANNON K   EXIT E" % [
			vehicle_health, vehicle_max_health
		]
	else:
		_on_player_inventory_changed(player.current_weapon, player.ammo, player.grenade_count, player.score, player.unlocked_weapons)


func _update_vitals(current_health: int, maximum_health: int, current_lives: int) -> void:
	vitals.text = "HEALTH %d/%d   LIVES %d   CHECKPOINT %s" % [
		current_health, maximum_health, current_lives, checkpoint_label
	]


func _on_game_over() -> void:
	_show_result_screen(false)


func _on_enemy_died(_enemy: Enemy) -> void:
	player.apply_pickup("score", 100)


func _on_boss_awakened() -> void:
	boss_hud.visible = true
	status.text = "BOSS: IRON COLOSSUS"


func _on_boss_health_changed(current: int, maximum: int) -> void:
	boss_health_bar.max_value = maximum
	boss_health_bar.value = current


func _on_boss_phase_changed(phase: int, current_health: int, maximum_health: int) -> void:
	boss_phase_label.text = "PHASE %d" % phase
	_on_boss_health_changed(current_health, maximum_health)


func _on_boss_defeated() -> void:
	player.apply_pickup("score", 10000)
	boss_hud.visible = false
	_show_result_screen(true)


func _show_result_screen(victory: bool) -> void:
	if result_open:
		return
	result_open = true
	var result := RESULT_SCREEN_SCENE.instantiate() as Control
	result.set("victory", victory)
	result.set("final_score", player.score)
	result.set("high_score", SAVE_DATA.record_score(player.score))
	add_child(result)
	get_tree().paused = true
