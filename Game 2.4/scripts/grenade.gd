class_name Grenade
extends CharacterBody2D
## A bouncing arc projectile that damages nearby enemies and crates when it bursts.

signal exploded(blast_position: Vector2, radius: float)

const GRAVITY: float = 900.0
const FUSE_TIME: float = 1.45
const BLAST_RADIUS: float = 142.0
const BLAST_DAMAGE: int = 4
const BLAST_VISUAL_TIME: float = 0.24

var fuse_timer: float = FUSE_TIME
var is_exploded: bool = false
var explosion_age: float = 0.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	collision_layer = 8
	collision_mask = 5
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	animated_sprite.play(&"idle")


func launch(initial_velocity: Vector2) -> void:
	velocity = initial_velocity


func _physics_process(delta: float) -> void:
	if is_exploded:
		explosion_age += delta
		queue_redraw()
		if explosion_age >= BLAST_VISUAL_TIME:
			queue_free()
		return

	fuse_timer -= delta
	velocity.y += GRAVITY * delta
	var collision := move_and_collide(velocity * delta)
	if collision != null:
		var hit: Object = collision.get_collider()
		if hit is Node and hit.is_in_group("enemies"):
			_explode()
		elif collision.get_normal().y < -0.55:
			velocity.y = -absf(velocity.y) * 0.42
			velocity.x *= 0.72
		else:
			velocity = velocity.bounce(collision.get_normal()) * 0.55
	if fuse_timer <= 0.0:
		_explode()
	queue_redraw()


func _explode() -> void:
	if is_exploded:
		return
	is_exploded = true
	velocity = Vector2.ZERO
	animated_sprite.visible = false
	collision_layer = 0
	collision_mask = 0
	$CollisionShape2D.set_deferred("disabled", true)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy is Node2D and enemy.global_position.distance_to(global_position) <= BLAST_RADIUS:
			if enemy.has_method("take_damage"):
				enemy.call("take_damage", BLAST_DAMAGE, global_position)
	for crate in get_tree().get_nodes_in_group("destructibles"):
		if crate is Node2D and crate.global_position.distance_to(global_position) <= BLAST_RADIUS:
			if crate.has_method("take_damage"):
				crate.call("take_damage", BLAST_DAMAGE, global_position)
	GamePool.spawn_effect("explosion", global_position, Vector2.RIGHT, 1.25)
	AudioManager.play_sfx("explosion")
	var scene: Node = get_tree().current_scene
	if scene != null and scene.has_method("request_camera_shake"):
		scene.call("request_camera_shake", 12.0, 0.3)
	exploded.emit(global_position, BLAST_RADIUS)
	queue_redraw()


func _draw() -> void:
	if not is_exploded:
		return
	var progress: float = clampf(explosion_age / BLAST_VISUAL_TIME, 0.0, 1.0)
	var radius: float = lerpf(18.0, BLAST_RADIUS, progress)
	draw_circle(Vector2.ZERO, radius, Color(1.0, 0.48, 0.15, 0.2 * (1.0 - progress)))
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color("ffd16b"), 5.0, false)
