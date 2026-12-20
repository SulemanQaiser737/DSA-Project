class_name RideableTank
extends CharacterBody2D
## A compact player-controlled tank with its own armor and two weapon systems.

signal health_changed(current: int, maximum: int)
signal destroyed(tank: RideableTank)

const SHELL_SCENE: PackedScene = preload("res://scenes/tank_shell.tscn")

@export var max_health: int = 12
@export var drive_speed: float = 205.0

var health: int = 12
var occupied_player: Player
var facing: int = 1
var aim_direction: Vector2 = Vector2.RIGHT
var machine_gun_cooldown: float = 0.0
var cannon_cooldown: float = 0.0
var entry_lock: float = 0.0
var hit_flash_timer: float = 0.0
var is_destroyed: bool = false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	add_to_group("vehicles")
	health = max_health
	collision_layer = 2
	collision_mask = 1
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	animated_sprite.play(&"tank_idle_animation")
	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	if is_destroyed:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + 1050.0 * delta, 900.0)
	else:
		velocity.y = 0.0
	if machine_gun_cooldown > 0.0:
		machine_gun_cooldown -= delta
	if cannon_cooldown > 0.0:
		cannon_cooldown -= delta
	if hit_flash_timer > 0.0:
		hit_flash_timer -= delta
	animated_sprite.modulate = Color("f2dfb4") if hit_flash_timer > 0.0 else Color.WHITE

	if occupied_player != null and is_instance_valid(occupied_player):
		occupied_player.global_position = global_position
		_drive_and_fire(delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 650.0 * delta)

	move_and_slide()
	if occupied_player != null and is_instance_valid(occupied_player):
		occupied_player.global_position = global_position
	_update_animation()


func _drive_and_fire(delta: float) -> void:
	var move_axis: float = Input.get_axis("move_left", "move_right")
	if move_axis != 0.0:
		facing = 1 if move_axis > 0.0 else -1
		velocity.x = move_axis * drive_speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, 900.0 * delta)

	if Input.is_action_pressed("aim_up"):
		aim_direction = Vector2(float(facing) * 0.38, -1.0).normalized()
	elif Input.is_action_pressed("aim_down"):
		aim_direction = Vector2(float(facing) * 0.8, 0.6).normalized()
	else:
		aim_direction = Vector2(float(facing), 0.0)

	if Input.is_action_pressed("shoot") and machine_gun_cooldown <= 0.0:
		_fire_machine_gun()
		machine_gun_cooldown = 0.11
	if Input.is_action_pressed("vehicle_cannon") and cannon_cooldown <= 0.0:
		_fire_cannon()
		cannon_cooldown = 1.1

	if entry_lock > 0.0:
		entry_lock -= delta
	elif Input.is_action_just_pressed("interact"):
		exit_vehicle(false)


func try_enter(player: Player) -> bool:
	if is_destroyed or occupied_player != null or global_position.distance_to(player.global_position) > 105.0:
		return false
	occupied_player = player
	add_to_group("players")
	entry_lock = 0.25
	player.enter_vehicle(self)
	queue_redraw()
	return true


func exit_vehicle(was_destroyed: bool) -> void:
	if occupied_player == null or not is_instance_valid(occupied_player):
		return
	var player := occupied_player
	occupied_player = null
	if is_in_group("players"):
		remove_from_group("players")
	var ejection_position := global_position + Vector2(float(facing) * 78.0, -8.0)
	player.exit_vehicle(self, ejection_position, was_destroyed)
	queue_redraw()


func take_damage(amount: int, _source_position: Vector2 = Vector2.ZERO) -> void:
	if is_destroyed or amount <= 0:
		return
	health = maxi(0, health - amount)
	hit_flash_timer = 0.14
	GamePool.spawn_effect("spark", global_position + Vector2(0.0, -35.0), aim_direction, 0.9)
	AudioManager.play_sfx("hit")
	health_changed.emit(health, max_health)
	queue_redraw()
	if health == 0:
		is_destroyed = true
		collision_layer = 0
		collision_mask = 0
		$CollisionShape2D.set_deferred("disabled", true)
		animated_sprite.modulate = Color.WHITE
		exit_vehicle(true)
		destroyed.emit(self)
		queue_free()


func _fire_machine_gun() -> void:
	var shot_direction: Vector2 = aim_direction.rotated(randf_range(-0.035, 0.035))
	var muzzle := global_position + Vector2(aim_direction.x * 62.0, -46.0 + aim_direction.y * 26.0)
	GamePool.spawn_bullet(muzzle, shot_direction, "player", "machine_gun", 1, 1500.0, 0, 1150.0)
	AudioManager.play_sfx("shoot")


func _fire_cannon() -> void:
	var shell := SHELL_SCENE.instantiate() as TankShell
	var muzzle := global_position + Vector2(aim_direction.x * 65.0, -48.0 + aim_direction.y * 23.0)
	shell.global_position = muzzle
	get_tree().current_scene.add_child(shell)
	shell.launch(aim_direction)
	GamePool.spawn_effect("muzzle", muzzle, aim_direction, 1.3)
	AudioManager.play_sfx("cannon")


func _update_animation() -> void:
	if is_destroyed:
		return
	animated_sprite.flip_h = facing < 0
	if absf(velocity.x) > 12.0:
		_play_animation(&"tank_moving")
	else:
		_play_animation(&"tank_idle_animation")


func _play_animation(animation_name: StringName) -> void:
	if animated_sprite.animation != animation_name or not animated_sprite.is_playing():
		animated_sprite.play(animation_name)


func _draw() -> void:
	if occupied_player != null and is_instance_valid(occupied_player):
		draw_rect(Rect2(-32.0, -78.0, 64.0, 6.0), Color("26313a"))
		draw_rect(Rect2(-30.0, -76.0, 60.0 * float(health) / float(max_health), 2.0), Color("8fd178"))
