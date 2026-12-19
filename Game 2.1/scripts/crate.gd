class_name DestructibleCrate
extends StaticBody2D
## A breakable wood crate that drops one random consumable or score item.

signal destroyed(crate: DestructibleCrate, drop_type: String)

const PICKUP_SCENE: PackedScene = preload("res://scenes/pickup.tscn")

@export var max_health: int = 3

var health: int = 3
var flash_timer: float = 0.0
var is_destroyed: bool = false


func _ready() -> void:
	add_to_group("crates")
	add_to_group("destructibles")
	health = max_health
	collision_layer = 1
	queue_redraw()


func _process(delta: float) -> void:
	if flash_timer > 0.0:
		flash_timer -= delta
		queue_redraw()


func take_damage(amount: int, _source_position: Vector2 = Vector2.ZERO) -> void:
	if is_destroyed or amount <= 0:
		return
	health = maxi(0, health - amount)
	flash_timer = 0.1
	GamePool.spawn_effect("spark", global_position + Vector2(0.0, -24.0), Vector2.UP, 0.8)
	AudioManager.play_sfx("hit")
	queue_redraw()
	if health == 0:
		_break_open()


func _break_open() -> void:
	if is_destroyed:
		return
	is_destroyed = true
	GamePool.spawn_effect("explosion", global_position + Vector2(0.0, -24.0), Vector2.RIGHT, 0.5)
	AudioManager.play_sfx("explosion")
	var options: Array[String] = ["health", "grenade", "score", "machine_gun", "shotgun"]
	var drop_type: String = options[randi_range(0, options.size() - 1)]
	var pickup := PICKUP_SCENE.instantiate() as Pickup
	pickup.pickup_type = drop_type
	pickup.amount = _drop_amount(drop_type)
	pickup.global_position = global_position + Vector2(0.0, -28.0)
	get_tree().current_scene.add_child(pickup)
	destroyed.emit(self, drop_type)
	queue_free()


func _drop_amount(drop_type: String) -> int:
	match drop_type:
		"health":
			return 1
		"grenade":
			return 2
		"score":
			return 500
		"machine_gun":
			return 100
		"shotgun":
			return 12
	return 1


func _draw() -> void:
	var wood := Color("ecc788") if flash_timer > 0.0 else Color("986340")
	draw_rect(Rect2(-24.0, -48.0, 48.0, 48.0), Color("332b26"))
	draw_rect(Rect2(-21.0, -45.0, 42.0, 42.0), wood)
	draw_rect(Rect2(-18.0, -42.0, 36.0, 6.0), Color("bd8b56"))
	draw_rect(Rect2(-18.0, -30.0, 36.0, 5.0), Color("71472f"))
	draw_rect(Rect2(-18.0, -15.0, 36.0, 5.0), Color("71472f"))
	draw_line(Vector2(-15.0, -39.0), Vector2(15.0, -9.0), Color("c4905d"), 3.0)
	draw_line(Vector2(15.0, -39.0), Vector2(-15.0, -9.0), Color("c4905d"), 3.0)
