class_name Player
extends CharacterBody2D
## Lightweight run-and-gun movement controller with a small animation-ready state machine.

signal state_changed(new_state: String)
signal shot_fired(direction: Vector2)
signal health_changed(current: int, maximum: int)
signal lives_changed(current: int)
signal checkpoint_changed(checkpoint_world_position: Vector2)
signal respawned()
signal game_over()
signal inventory_changed(weapon: String, ammo: int, grenades: int, score: int, weapon_slots: Array)
signal vehicle_changed(is_riding: bool, vehicle_health: int, vehicle_max_health: int)

const GRENADE_SCENE: PackedScene = preload("res://scenes/grenade.tscn")
const PLAYER_ANIMATION_BUILDER = preload("res://scripts/player_sprite_frames.gd")
const RUN_SPEED: float = 270.0
const CROUCH_SPEED: float = 110.0
const JUMP_SPEED: float = -470.0
const FIRE_INTERVAL: float = 0.22
const GRAVITY: float = 1200.0
const MAX_FALL_SPEED: float = 900.0
const STARTING_HEALTH: int = 3
const STARTING_LIVES: int = 3
const RESPAWN_DELAY: float = 0.85
const WEAPON_SLOT_COUNT: int = 5

enum PlayerState { IDLE, MOVE, RUN, JUMP, CROUCH, SHOOT, GRENADE, ATTACK, HURT, DEAD }

@onready var body_collision: CollisionShape2D = $BodyCollision
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var facing: int = 1
var aim_vertical: int = 0
var is_crouching: bool = false
var fire_cooldown: float = 0.0
var shoot_state_timer: float = 0.0
var current_state: PlayerState = PlayerState.IDLE
var max_health: int = STARTING_HEALTH
var health: int = STARTING_HEALTH
var lives: int = STARTING_LIVES
var invincibility_timer: float = 0.0
var respawn_timer: float = 0.0
var checkpoint_position: Vector2 = Vector2(640.0, 608.0)
var is_eliminated: bool = false
var current_weapon: String = "pistol"
var ammo: int = 0
var unlocked_weapons: Array[String] = ["pistol"]
var ammo_by_weapon: Dictionary = {
	"machine_gun": 0,
	"shotgun": 0,
	"flamethrower": 0,
}
var grenade_count: int = 3
var score: int = 0
var active_vehicle: RideableTank
var melee_cooldown: float = 0.0
var knife_timer: float = 0.0
var action_animation: StringName = &""
var is_throwing := false


func _ready() -> void:
	# Each player owns its collider so changing stance cannot affect another instance.
	body_collision.shape = body_collision.shape.duplicate()
	if animated_sprite.sprite_frames == null:
		animated_sprite.sprite_frames = SpriteFrames.new()
	PLAYER_ANIMATION_BUILDER.ensure_animations(animated_sprite.sprite_frames)
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	animated_sprite.animation_finished.connect(_on_animation_finished)
	animated_sprite.play(&"idle")
	add_to_group("players")
	health_changed.emit(health, max_health)
	lives_changed.emit(lives)
	_emit_inventory()


func _physics_process(delta: float) -> void:
	if is_eliminated:
		velocity = Vector2.ZERO
		if lives > 0 and respawn_timer > 0.0:
			respawn_timer -= delta
			if respawn_timer <= 0.0:
				_respawn()
		return

	if invincibility_timer > 0.0:
		invincibility_timer -= delta
		modulate = Color("ff9a79") if int(invincibility_timer * 14.0) % 2 == 0 else Color.WHITE
	else:
		modulate = Color.WHITE

	if active_vehicle != null:
		if is_instance_valid(active_vehicle):
			global_position = active_vehicle.global_position
			return
		active_vehicle = null
		body_collision.set_deferred("disabled", false)
		animated_sprite.visible = true

	_update_weapon_selection()

	if Input.is_action_just_pressed("interact"):
		_try_enter_nearby_vehicle()
		if active_vehicle != null:
			return

	# Apply gravity and allow jump height to depend on how long jump is held.
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
	elif velocity.y > 0.0:
		velocity.y = 0.0

	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crouching:
		velocity.y = JUMP_SPEED
		AudioManager.play_sfx("jump")
	elif Input.is_action_just_released("jump"):
		if velocity.y < 0.0:
			velocity.y *= 0.48

	_update_aim_and_stance()
	_update_horizontal_movement()
	if is_throwing and absf(velocity.x) > 1.0:
		is_throwing = false
		action_animation = &""
	_update_cooldowns(delta)

	if Input.is_action_pressed("shoot") and fire_cooldown <= 0.0:
		_fire_weapon()
	if Input.is_action_just_pressed("grenade"):
		_throw_grenade()
	if Input.is_action_just_pressed("melee") and melee_cooldown <= 0.0:
		_knife_attack()

	move_and_slide()
	_update_state()
	_update_animation()


func _update_aim_and_stance() -> void:
	aim_vertical = 0
	if Input.is_action_pressed("aim_up"):
		aim_vertical = -1
	elif Input.is_action_pressed("aim_down"):
		aim_vertical = 1

	is_crouching = is_on_floor() and Input.is_action_pressed("crouch")
	if is_crouching:
		velocity.y = 0.0

	var move_axis: float = Input.get_axis("move_left", "move_right")
	if move_axis != 0.0:
		facing = 1 if move_axis > 0.0 else -1

	_update_collision_shape()


func _update_horizontal_movement() -> void:
	var move_axis: float = Input.get_axis("move_left", "move_right")
	var speed: float = CROUCH_SPEED if is_crouching else RUN_SPEED
	velocity.x = move_axis * speed


func _update_collision_shape() -> void:
	var rectangle := body_collision.shape as RectangleShape2D
	if rectangle == null:
		return
	if is_crouching:
		rectangle.size = Vector2(30.0, 26.0)
		body_collision.position = Vector2(0.0, -13.0)
	else:
		rectangle.size = Vector2(26.0, 48.0)
		body_collision.position = Vector2(0.0, -24.0)


func _update_cooldowns(delta: float) -> void:
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	shoot_state_timer = maxf(0.0, shoot_state_timer - delta)
	melee_cooldown = maxf(0.0, melee_cooldown - delta)
	knife_timer = maxf(0.0, knife_timer - delta)


func _fire_weapon() -> void:
	AudioManager.play_sfx("shoot")
	var direction := _get_shot_direction()
	var muzzle_height: float = -17.0 if is_crouching else -29.0
	var muzzle := global_position + Vector2(facing * 24.0, muzzle_height)
	match current_weapon:
		"machine_gun":
			_fire_bullet(muzzle, direction.rotated(randf_range(-0.055, 0.055)), "machine_gun", 1, 0, 1500.0)
			fire_cooldown = 0.075
			_consume_ammo()
		"shotgun":
			for _pellet in range(7):
				_fire_bullet(muzzle, direction.rotated(randf_range(-0.24, 0.24)), "shotgun", 1, 0, 720.0)
			fire_cooldown = 0.62
			_consume_ammo()
		"flamethrower":
			_fire_bullet(muzzle, direction.rotated(randf_range(-0.16, 0.16)), "flame", 1, 5, 340.0)
			fire_cooldown = 0.07
			_consume_ammo()
		_:
			_fire_bullet(muzzle, direction, "pistol", 1, 0, 2800.0)
			fire_cooldown = FIRE_INTERVAL
	shoot_state_timer = 0.18


func _fire_bullet(origin: Vector2, direction: Vector2, style: String, damage: int, pierces: int, max_range: float) -> void:
	GamePool.spawn_bullet(origin, direction, "player", style, damage, max_range, pierces)
	shot_fired.emit(direction)


func _consume_ammo() -> void:
	ammo = maxi(0, ammo - 1)
	if current_weapon != "pistol":
		ammo_by_weapon[current_weapon] = ammo
	if ammo == 0:
		current_weapon = "pistol"
	_emit_inventory()


func _throw_grenade() -> void:
	if grenade_count <= 0:
		return
	grenade_count -= 1
	is_throwing = true
	_start_action_animation(&"grenade")
	var grenade := GRENADE_SCENE.instantiate() as Grenade
	grenade.global_position = global_position + Vector2(float(facing) * 14.0, -28.0)
	get_tree().current_scene.add_child(grenade)
	var throw_y: float = -500.0 if aim_vertical < 0 else -385.0
	grenade.launch(Vector2(float(facing) * 250.0, throw_y))
	_emit_inventory()


func apply_pickup(pickup_type: String, amount: int) -> void:
	match pickup_type:
		"health":
			health = mini(max_health, health + amount)
			health_changed.emit(health, max_health)
		"grenade":
			grenade_count += amount
		"score":
			score += amount
		"machine_gun", "shotgun", "flamethrower":
			if not unlocked_weapons.has(pickup_type) and unlocked_weapons.size() < WEAPON_SLOT_COUNT:
				unlocked_weapons.append(pickup_type)
			ammo_by_weapon[pickup_type] = int(ammo_by_weapon.get(pickup_type, 0)) + maxi(0, amount)
			_equip_weapon(pickup_type)
	_emit_inventory()


func _emit_inventory() -> void:
	inventory_changed.emit(current_weapon, ammo, grenade_count, score, unlocked_weapons.duplicate())


func _update_weapon_selection() -> void:
	for slot_number in range(1, WEAPON_SLOT_COUNT + 1):
		if Input.is_action_just_pressed("weapon_slot_%d" % slot_number):
			_equip_weapon_slot(slot_number - 1)
	if Input.is_action_just_pressed("weapon_previous"):
		_cycle_weapon(-1)
	elif Input.is_action_just_pressed("weapon_next"):
		_cycle_weapon(1)


func _equip_weapon_slot(slot_index: int) -> void:
	if slot_index < 0 or slot_index >= unlocked_weapons.size():
		return
	_equip_weapon(unlocked_weapons[slot_index])


func _equip_weapon(weapon_name: String) -> void:
	if not unlocked_weapons.has(weapon_name):
		return
	if weapon_name != "pistol" and int(ammo_by_weapon.get(weapon_name, 0)) <= 0:
		return
	current_weapon = weapon_name
	ammo = 0 if weapon_name == "pistol" else int(ammo_by_weapon.get(weapon_name, 0))
	_emit_inventory()


func _cycle_weapon(direction: int) -> void:
	if unlocked_weapons.size() <= 1:
		return
	var current_index: int = maxi(0, unlocked_weapons.find(current_weapon))
	for step in range(1, unlocked_weapons.size() + 1):
		var slot_index: int = posmod(current_index + direction * step, unlocked_weapons.size())
		var candidate: String = unlocked_weapons[slot_index]
		if candidate == "pistol" or int(ammo_by_weapon.get(candidate, 0)) > 0:
			_equip_weapon(candidate)
			return


func _try_enter_nearby_vehicle() -> void:
	var nearest_vehicle: RideableTank
	var nearest_distance: float = 105.0
	for candidate in get_tree().get_nodes_in_group("vehicles"):
		if not candidate is RideableTank or candidate.is_destroyed:
			continue
		var distance: float = global_position.distance_to(candidate.global_position)
		if distance < nearest_distance:
			nearest_vehicle = candidate
			nearest_distance = distance
	if nearest_vehicle != null:
		nearest_vehicle.try_enter(self)


func enter_vehicle(vehicle: RideableTank) -> void:
	if active_vehicle != null:
		return
	active_vehicle = vehicle
	velocity = Vector2.ZERO
	global_position = vehicle.global_position
	body_collision.set_deferred("disabled", true)
	animated_sprite.visible = false
	if not vehicle.health_changed.is_connected(_on_vehicle_health_changed):
		vehicle.health_changed.connect(_on_vehicle_health_changed)
	vehicle_changed.emit(true, vehicle.health, vehicle.max_health)


func exit_vehicle(vehicle: RideableTank, exit_position: Vector2, was_destroyed: bool) -> void:
	if active_vehicle != vehicle:
		return
	active_vehicle = null
	global_position = exit_position
	velocity = Vector2.ZERO
	body_collision.set_deferred("disabled", false)
	animated_sprite.visible = true
	if was_destroyed:
		invincibility_timer = maxf(invincibility_timer, 0.9)
	vehicle_changed.emit(false, 0, 0)


func _on_vehicle_health_changed(current: int, maximum: int) -> void:
	if active_vehicle != null and is_instance_valid(active_vehicle):
		vehicle_changed.emit(true, current, maximum)


func _knife_attack() -> void:
	knife_timer = 0.16
	melee_cooldown = 0.42
	_start_action_animation(&"slash")
	var closest_enemy: Node2D
	var closest_distance: float = 58.0
	for candidate in get_tree().get_nodes_in_group("enemies"):
		if not candidate is Node2D:
			continue
		var offset: Vector2 = candidate.global_position - global_position
		var distance: float = offset.length()
		if distance <= closest_distance and absf(offset.y) <= 52.0 and offset.x * float(facing) >= -12.0:
			closest_enemy = candidate
			closest_distance = distance
	if closest_enemy != null and closest_enemy.has_method("take_damage"):
		closest_enemy.call("take_damage", 2, global_position)


func _get_shot_direction() -> Vector2:
	if aim_vertical < 0:
		return Vector2(float(facing) * 0.42, -1.0).normalized()
	if aim_vertical > 0:
		return Vector2(float(facing) * 0.8, 0.6).normalized()
	return Vector2(float(facing), 0.0)


func _update_state() -> void:
	var next_state: PlayerState
	if is_eliminated:
		next_state = PlayerState.DEAD
	elif action_animation == &"grenade":
		next_state = PlayerState.GRENADE
	elif action_animation == &"slash":
		next_state = PlayerState.ATTACK
	elif action_animation == &"hurt":
		next_state = PlayerState.HURT
	elif shoot_state_timer > 0.0:
		next_state = PlayerState.SHOOT
	elif not is_on_floor():
		next_state = PlayerState.JUMP
	elif is_crouching:
		next_state = PlayerState.RUN if absf(velocity.x) > 1.0 else PlayerState.CROUCH
	elif absf(velocity.x) > 1.0:
		# The Move sheet is used when the player walks while aiming vertically.
		next_state = PlayerState.MOVE if aim_vertical != 0 else PlayerState.RUN
	else:
		next_state = PlayerState.IDLE

	if next_state != current_state:
		current_state = next_state
		state_changed.emit(_state_name(current_state))


func _update_animation() -> void:
	animated_sprite.flip_h = facing < 0
	animated_sprite.position.x = 15.0 * float(facing)
	var animation_name: StringName
	match current_state:
		PlayerState.MOVE:
			animation_name = &"move"
		PlayerState.RUN:
			animation_name = &"run"
		PlayerState.JUMP:
			# There is no jump pose in the supplied sheet, so use its movement cycle.
			animation_name = &"move"
		PlayerState.CROUCH:
			animation_name = &"crouch"
		PlayerState.SHOOT:
			animation_name = &"shoot"
		PlayerState.GRENADE:
			animation_name = &"grenade"
		PlayerState.ATTACK:
			animation_name = &"slash"
		PlayerState.HURT:
			animation_name = &"hurt"
		PlayerState.DEAD:
			animation_name = &"dead"
		_:
			animation_name = &"idle"

	if animated_sprite.animation != animation_name or not animated_sprite.is_playing():
		animated_sprite.play(animation_name)


func _start_action_animation(animation_name: StringName) -> void:
	if not animated_sprite.sprite_frames.has_animation(animation_name):
		return
	if animation_name != &"grenade":
		is_throwing = false
	action_animation = animation_name
	# These action clips must finish so control returns to movement afterward.
	animated_sprite.sprite_frames.set_animation_loop(animation_name, false)
	animated_sprite.play(animation_name)
	animated_sprite.frame = 0
	animated_sprite.frame_progress = 0.0
	_update_state()


func _on_animation_finished() -> void:
	if action_animation == &"" or animated_sprite.animation != action_animation:
		return
	if action_animation == &"grenade":
		is_throwing = false
	action_animation = &""
	_update_state()
	_update_animation()


func _state_name(state: PlayerState) -> String:
	match state:
		PlayerState.MOVE:
			return "MOVE"
		PlayerState.RUN:
			return "RUN"
		PlayerState.JUMP:
			return "JUMP"
		PlayerState.CROUCH:
			return "CROUCH"
		PlayerState.SHOOT:
			return "SHOOT"
		PlayerState.GRENADE:
			return "GRENADE"
		PlayerState.ATTACK:
			return "ATTACK"
		PlayerState.HURT:
			return "HURT"
		PlayerState.DEAD:
			return "DEAD"
		_:
			return "IDLE"


func is_shooting() -> bool:
	return current_state == PlayerState.SHOOT


func take_damage(amount: int, source_position: Vector2 = Vector2.ZERO) -> void:
	if is_eliminated or invincibility_timer > 0.0 or amount <= 0:
		return
	health = maxi(0, health - amount)
	invincibility_timer = 1.2
	GamePool.spawn_effect("spark", global_position + Vector2(0.0, -25.0), Vector2(float(facing), -0.3), 0.9)
	AudioManager.play_sfx("hit")
	_start_action_animation(&"hurt")
	if source_position != Vector2.ZERO:
		var knockback_direction: float = signf(global_position.x - source_position.x)
		if knockback_direction == 0.0:
			knockback_direction = -float(facing)
		velocity.x = knockback_direction * 190.0
		if is_on_floor():
			velocity.y = -130.0
	health_changed.emit(health, max_health)
	if health == 0:
		_die()


func force_death() -> void:
	if not is_eliminated:
		if active_vehicle != null and is_instance_valid(active_vehicle):
			active_vehicle.exit_vehicle(false)
		health = 0
		health_changed.emit(health, max_health)
		_die()


func activate_checkpoint(checkpoint_world_position: Vector2) -> void:
	if checkpoint_world_position.x <= checkpoint_position.x:
		return
	checkpoint_position = checkpoint_world_position
	checkpoint_changed.emit(checkpoint_position)


func _die() -> void:
	if is_eliminated:
		return
	if active_vehicle != null and is_instance_valid(active_vehicle):
		active_vehicle.exit_vehicle(false)
	is_eliminated = true
	is_throwing = false
	action_animation = &""
	velocity = Vector2.ZERO
	if animated_sprite.sprite_frames.has_animation(&"dead"):
		animated_sprite.sprite_frames.set_animation_loop(&"dead", false)
	current_state = PlayerState.DEAD
	state_changed.emit("DEAD")
	_update_animation()
	lives = maxi(0, lives - 1)
	lives_changed.emit(lives)
	if lives > 0:
		respawn_timer = RESPAWN_DELAY
	else:
		game_over.emit()


func _respawn() -> void:
	global_position = checkpoint_position
	velocity = Vector2.ZERO
	health = max_health
	invincibility_timer = 1.5
	is_eliminated = false
	is_throwing = false
	action_animation = &""
	animated_sprite.visible = true
	modulate = Color.WHITE
	current_state = PlayerState.IDLE
	animated_sprite.play(&"idle")
	state_changed.emit("IDLE")
	health_changed.emit(health, max_health)
	respawned.emit()
