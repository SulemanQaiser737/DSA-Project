extends Area2D
## Reusable pistol projectile with a short lifetime and screen-exit cleanup.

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


func _ready() -> void:
	collision_layer = 8
	collision_mask = 5 if faction == "player" else 3
	rotation = direction.angle()
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)


func _physics_process(delta: float) -> void:
	var step: Vector2 = direction * speed * delta
	global_position += step
	distance_travelled += step.length()
	lifetime += delta
	if lifetime >= MAX_LIFETIME or distance_travelled >= max_distance:
		queue_free()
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
			draw_rect(Rect2(-Vector2(6.0, 2.0), Vector2(12.0, 4.0)), Color("ffe58a"))
			draw_rect(Rect2(-Vector2(2.0, 1.0), Vector2(6.0, 2.0)), Color("fff9d2"))


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("crates"):
		if faction == "player" and body.has_method("take_damage"):
			body.call("take_damage", damage, global_position)
		queue_free()
		return
	if faction == "player" and body.is_in_group("enemies"):
		if body.has_method("take_damage"):
			body.call("take_damage", damage, global_position)
		if pierces_remaining > 0:
			pierces_remaining -= 1
			return
	elif faction == "enemy" and body.is_in_group("players"):
		if body.has_method("take_damage"):
			body.call("take_damage", damage, global_position)
	queue_free()
