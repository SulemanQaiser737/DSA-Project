class_name Pickup
extends Area2D
## Small reusable pickup with a type and amount configured by the level or a crate.

signal collected(pickup: Pickup, player: Node2D)

@export var pickup_type: String = "health"
@export var amount: int = 1

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var machine_gun_sprite: AnimatedSprite2D = $machineSprite2D2
@onready var shotgun_sprite: AnimatedSprite2D = $ShotgunSprite2D3


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	# Grenade pickups use the same pixel sprite as the thrown grenade.
	animated_sprite.visible = pickup_type == "grenade"
	if animated_sprite.visible:
		animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		animated_sprite.play(&"idle")
	# Weapon pickups use their own SpriteFrames clips, both named "default".
	machine_gun_sprite.visible = pickup_type == "machine_gun"
	if machine_gun_sprite.visible:
		machine_gun_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		machine_gun_sprite.play(&"default")
	shotgun_sprite.visible = pickup_type == "shotgun"
	if shotgun_sprite.visible:
		shotgun_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		shotgun_sprite.play(&"default")
	body_entered.connect(_on_body_entered)


func _draw() -> void:
	if pickup_type == "grenade" or pickup_type == "machine_gun" or pickup_type == "shotgun":
		return
	var fill := Color("78d68b")
	match pickup_type:
		"machine_gun":
			fill = Color("e6bd57")
		"shotgun":
			fill = Color("e28b4e")
		"flamethrower":
			fill = Color("ef7650")
		"score":
			fill = Color("f2d46c")
	draw_circle(Vector2.ZERO, 15.0, Color("202b36"))
	draw_circle(Vector2.ZERO, 12.0, fill)
	match pickup_type:
		"health":
			draw_rect(Rect2(-3.0, -8.0, 6.0, 16.0), Color.WHITE)
			draw_rect(Rect2(-8.0, -3.0, 16.0, 6.0), Color.WHITE)
		"score":
			draw_string(ThemeDB.fallback_font, Vector2(-5.0, 5.0), "$", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("6f5725"))
		_:
			draw_rect(Rect2(-7.0, -3.0, 14.0, 6.0), Color("333b43"))
			draw_rect(Rect2(-2.0, -6.0, 4.0, 12.0), Color("333b43"))


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("players") or not body.has_method("apply_pickup"):
		return
	body.call("apply_pickup", pickup_type, amount)
	AudioManager.play_sfx("pickup")
	collected.emit(self, body)
	queue_free()
