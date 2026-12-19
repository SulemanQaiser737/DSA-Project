class_name EndBoss
extends Enemy
## Three-stage end-of-level boss with aimed bursts, fan volleys, and ground sweeps.

signal boss_awakened()
signal phase_changed(phase: int, current_health: int, maximum_health: int)
signal boss_defeated()

const ENEMY_BULLET_SCENE: PackedScene = preload("res://scenes/bullet.tscn")

@export var sight_range: float = 650.0

var player: Player
var phase: int = 1
var attack_timer: float = 1.8
var attack_pattern: int = 0
var has_awakened: bool = false


func _ready() -> void:
	max_health = 90
	super._ready()
	enemy_kind = "boss"
	player = get_tree().get_first_node_in_group("players") as Player
	visual.queue_redraw()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	velocity.x = 0.0
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("players") as Player
	if player != null and is_instance_valid(player):
		var offset: Vector2 = player.global_position - global_position
		if offset.length() <= sight_range and absf(offset.y) < 250.0:
			if not has_awakened:
				has_awakened = true
				boss_awakened.emit()
			facing = 1 if offset.x > 0.0 else -1
			attack_timer -= delta
			if attack_timer <= 0.0:
				_run_attack(offset)
				attack_pattern = (attack_pattern + 1) % 3
				attack_timer = _attack_interval()
	super._physics_process(delta)
	visual.queue_redraw()


func take_damage(amount: int, source_position: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return
	var previous_phase: int = phase
	super.take_damage(amount, source_position)
	if is_dead:
		return
	if health <= 60:
		phase = 3 if health <= 30 else 2
	if phase != previous_phase:
		phase_changed.emit(phase, health, max_health)
		visual.queue_redraw()


func _attack_interval() -> float:
	match phase:
		2:
			return 1.3
		3:
			return 0.9
		_:
			return 1.8


func _run_attack(player_offset: Vector2) -> void:
	match attack_pattern:
		0:
			_fire_aimed_burst(player_offset)
		1:
			_fire_fan(player_offset)
		2:
			_fire_ground_sweep(player_offset)


func _fire_aimed_burst(player_offset: Vector2) -> void:
	var direction: Vector2 = player_offset.normalized()
	var muzzle := global_position + Vector2(float(facing) * 70.0, -58.0)
	for angle in [-0.12, 0.0, 0.12]:
		_fire_bullet(muzzle, direction.rotated(angle), 1, 800.0, "boss_aim")


func _fire_fan(player_offset: Vector2) -> void:
	var direction: Vector2 = player_offset.normalized()
	var muzzle := global_position + Vector2(float(facing) * 70.0, -52.0)
	var fan_width: float = 0.42 if phase < 3 else 0.56
	for index in range(5):
		var amount: float = float(index) / 4.0
		var angle: float = lerpf(-fan_width, fan_width, amount)
		_fire_bullet(muzzle, direction.rotated(angle), 1, 720.0, "boss_fan")


func _fire_ground_sweep(player_offset: Vector2) -> void:
	var direction := Vector2(player_offset.x, maxf(54.0, player_offset.y + 100.0)).normalized()
	var muzzle := global_position + Vector2(float(facing) * 70.0, -30.0)
	for index in range(7):
		var amount: float = float(index) / 6.0
		var angle: float = lerpf(-0.23, 0.23, amount)
		_fire_bullet(muzzle, direction.rotated(angle), 1, 680.0, "boss_sweep")


func _fire_bullet(origin: Vector2, direction: Vector2, damage: int, speed: float, style: String) -> void:
	var bullet := ENEMY_BULLET_SCENE.instantiate() as Area2D
	bullet.set("faction", "enemy")
	bullet.set("bullet_type", style)
	bullet.set("direction", direction)
	bullet.set("damage", damage)
	bullet.set("speed", speed)
	bullet.set("max_distance", 1400.0)
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = origin


func _die() -> void:
	if is_dead:
		return
	boss_defeated.emit()
	super._die()
