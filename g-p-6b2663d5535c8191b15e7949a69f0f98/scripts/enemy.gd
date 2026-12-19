class_name Enemy
extends CharacterBody2D
## Shared health, collision, hit reaction, and contact-damage behavior for enemies.

signal health_changed(current: int, maximum: int)
signal died(enemy: Enemy)

const GRAVITY := 1200.0

@export var max_health: int = 2
@export var contact_damage: int = 1

@onready var visual: Node2D = $Visual
@onready var contact_area: Area2D = $ContactArea

var health: int = 2
var facing: int = -1
var enemy_kind: String = "soldier"
var aim_direction: Vector2 = Vector2.LEFT
var hit_flash_timer: float = 0.0
var contact_cooldown: float = 0.0
var is_dead: bool = false


func _ready() -> void:
	add_to_group("enemies")
	health = max_health
	collision_layer = 4
	collision_mask = 3
	contact_area.body_entered.connect(_on_contact_area_body_entered)
	health_changed.emit(health, max_health)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, 900.0)
	else:
		velocity.y = 0.0
	if contact_cooldown > 0.0:
		contact_cooldown -= delta
	if hit_flash_timer > 0.0:
		hit_flash_timer -= delta
		visual.queue_redraw()
	if global_position.y > 900.0:
		_die()
		return
	move_and_slide()


func take_damage(amount: int, _source_position: Vector2 = Vector2.ZERO) -> void:
	if is_dead or amount <= 0:
		return
	health = maxi(0, health - amount)
	hit_flash_timer = 0.12
	GamePool.spawn_effect("spark", global_position, Vector2(float(facing), -0.2), 0.8)
	AudioManager.play_sfx("hit")
	health_changed.emit(health, max_health)
	visual.queue_redraw()
	if health == 0:
		_die()


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	GamePool.spawn_effect("explosion", global_position, Vector2.RIGHT, 0.42)
	died.emit(self)
	queue_free()


func _on_contact_area_body_entered(body: Node2D) -> void:
	if contact_cooldown > 0.0 or is_dead or not body.is_in_group("players"):
		return
	if body.has_method("take_damage"):
		body.call("take_damage", contact_damage, global_position)
		contact_cooldown = 0.8
