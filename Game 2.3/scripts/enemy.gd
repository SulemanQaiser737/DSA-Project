class_name Enemy
extends CharacterBody2D
## Shared health, collision, hit reaction, and contact-damage behavior for enemies.

signal health_changed(current: int, maximum: int)
signal died(enemy: Enemy)

const GRAVITY := 1200.0

@export var max_health: int = 2
@export var contact_damage: int = 1

@onready var visual: Node2D = get_node_or_null("Visual") as Node2D
@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
@onready var contact_area: Area2D = $ContactArea

var health: int = 2
var facing: int = -1
var enemy_kind: String = "soldier"
var aim_direction: Vector2 = Vector2.LEFT
var hit_flash_timer: float = 0.0
var contact_cooldown: float = 0.0
var is_dead: bool = false
var reaction_animation: StringName = &""
var reaction_animation_timer: float = 0.0


func _ready() -> void:
	add_to_group("enemies")
	health = max_health
	collision_layer = 4
	collision_mask = 3
	contact_area.body_entered.connect(_on_contact_area_body_entered)
	if animated_sprite != null:
		animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		# The sprite sheet is now the soldier's artwork; hide the old drawn placeholder.
		if visual != null:
			visual.visible = false
		animated_sprite.visible = true
		animated_sprite.play(&"idle")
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
	if reaction_animation_timer > 0.0:
		reaction_animation_timer = maxf(0.0, reaction_animation_timer - delta)
		if reaction_animation_timer <= 0.0:
			reaction_animation = &""
	if animated_sprite != null:
		animated_sprite.modulate = Color("fff2d7") if hit_flash_timer > 0.0 else Color.WHITE
	if global_position.y > 900.0:
		_die()
		return
	move_and_slide()
	_update_animation()


func take_damage(amount: int, _source_position: Vector2 = Vector2.ZERO) -> void:
	if is_dead or amount <= 0:
		return
	health = maxi(0, health - amount)
	hit_flash_timer = 0.12
	reaction_animation = &"damage taken"
	reaction_animation_timer = 0.75
	GamePool.spawn_effect("spark", global_position, Vector2(float(facing), -0.2), 0.8)
	AudioManager.play_sfx("hit")
	health_changed.emit(health, max_health)
	if visual != null:
		visual.queue_redraw()
	_update_animation()
	if health == 0:
		_die()


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	GamePool.spawn_effect("explosion", global_position, Vector2.RIGHT, 0.42)
	died.emit(self)
	queue_free()


func play_attack_animation() -> void:
	if is_dead or reaction_animation == &"damage taken":
		return
	reaction_animation = &"shoot"
	reaction_animation_timer = 0.55
	_update_animation()


func _update_animation() -> void:
	if animated_sprite == null:
		return
	animated_sprite.flip_h = facing < 0
	var next_animation: StringName = reaction_animation
	if next_animation == &"":
		if absf(velocity.x) > 3.0:
			next_animation = &"walk"
		else:
			next_animation = &"idle"
	# Don't restart a finished one-shot reaction every frame; looping idle/walk can restart.
	var is_looping_state := next_animation == &"idle" or next_animation == &"walk"
	if animated_sprite.animation != next_animation or (is_looping_state and not animated_sprite.is_playing()):
		animated_sprite.play(next_animation)


func _on_contact_area_body_entered(body: Node2D) -> void:
	if contact_cooldown > 0.0 or is_dead or not body.is_in_group("players"):
		return
	if body.has_method("take_damage"):
		body.call("take_damage", contact_damage, global_position)
		contact_cooldown = 0.8
