class_name PooledBullet
extends Area2D
## Reusable projectile; GamePool resets and reuses it after impact or expiry.

const SPEED: float = 820.0
const MAX_LIFETIME: float = 3.5

var direction: Vector2 = Vector2.RIGHT
var faction: String = "player"
var damage: int = 1
var bullet_type: String = "pistol"
var speed: float = SPEED
var max_distance: float = 2800.0
var pierces_remaining: int = 0
var lifetime: float = 0.0
var distance_travelled: float = 0.0
var active: bool = false


func _ready() -> void:
	z_index = 20
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(_on_screen_exited)
	deactivate()


func activate(origin: Vector2, shot_direction: Vector2, new_faction: String, style: String, hit_damage: int, travel_limit: float, pierces: int, travel_speed: float = SPEED) -> void:
	direction = shot_direction.normalized()
	faction = new_faction
	bullet_type = style
	damage = hit_damage
	max_distance = travel_limit
	pierces_remaining = pierces
	speed = travel_speed
	lifetime = 0.0
	distance_travelled = 0.0
	global_position = origin
	rotation = direction.angle()
	active = true
	visible = true
	collision_layer = 8
	collision_mask = 5 if faction == "player" else 3
	$CollisionShape2D.set_deferred("disabled", false)
	set_deferred("monitoring", true)
	set_physics_process(true)
	queue_redraw()


func deactivate() -> void:
	active = false
	visible = false
	collision_layer = 0
	collision_mask = 0
	set_deferred("monitoring", false)
	if has_node("CollisionShape2D"):
		$CollisionShape2D.set_deferred("disabled", true)
	set_physics_process(false)


func _physics_process(delta: float) -> void:
	var step: Vector2 = direction * speed * delta
	global_position += step
	distance_travelled += step.length()
	lifetime += delta
	if lifetime >= MAX_LIFETIME or distance_travelled >= max_distance:
		GamePool.return_bullet(self)
		return
	queue_redraw()


func _draw() -> void:
	match bullet_type:
		"flame":
			draw_rect(Rect2(-Vector2(8.0, 5.0), Vector2(16.0, 10.0)), Color("ee693f", 0.8))
			draw_rect(Rect2(-Vector2(4.0, 3.0), Vector2(8.0, 6.0)), Color("ffd26b"))
		"shotgun":
			draw_rect(Rect2(-Vector2(4.0, 3.0), Vector2(8.0, 6.0)), Color("ffd26b"))
		"machine_gun":
			draw_rect(Rect2(-Vector2(6.0, 2.0), Vector2(12.0, 4.0)), Color("b9ecf2"))
		_:
			var tint: Color = Color("ffe58a") if faction == "player" else Color("ff7466")
			draw_rect(Rect2(-Vector2(6.0, 2.0), Vector2(12.0, 4.0)), tint)
			draw_rect(Rect2(-Vector2(2.0, 1.0), Vector2(6.0, 2.0)), Color("fff9d2"))


func _on_body_entered(body: Node2D) -> void:
	if not active:
		return
	if body.is_in_group("crates"):
		if faction == "player" and body.has_method("take_damage"):
			body.call("take_damage", damage, global_position)
		GamePool.spawn_effect("spark", global_position, direction, 0.6)
		GamePool.return_bullet(self)
		return
	if faction == "player" and body.is_in_group("enemies"):
		if body.has_method("take_damage"):
			body.call("take_damage", damage, global_position)
		GamePool.spawn_effect("spark", global_position, direction, 0.65)
		if pierces_remaining > 0:
			pierces_remaining -= 1
			return
	elif faction == "enemy" and body.is_in_group("players"):
		if body.has_method("take_damage"):
			body.call("take_damage", damage, global_position)
		GamePool.spawn_effect("spark", global_position, direction, 0.65)
	GamePool.return_bullet(self)


func _on_screen_exited() -> void:
	if active:
		GamePool.return_bullet(self)
