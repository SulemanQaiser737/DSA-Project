class_name RescuablePOW
extends Area2D
## A prisoner who can be freed with the interact key to give a reward.

signal rescued(pow: RescuablePOW, reward_type: String, amount: int)

@export var reward_type: String = "score"
@export var reward_amount: int = 750

var nearby_player: Player
var is_rescued: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if is_rescued or nearby_player == null or not is_instance_valid(nearby_player):
		return
	if Input.is_action_just_pressed("interact"):
		_rescue()


func _draw() -> void:
	var shirt := Color("83a8b1")
	draw_rect(Rect2(-15.0, -44.0, 30.0, 30.0), shirt)
	draw_rect(Rect2(-11.0, -59.0, 22.0, 17.0), Color("d3a779"))
	draw_rect(Rect2(-13.0, -62.0, 26.0, 6.0), Color("72503e"))
	draw_rect(Rect2(-24.0, -14.0, 48.0, 5.0), Color("6e7778"))
	draw_line(Vector2(-20.0, -14.0), Vector2(-20.0, -67.0), Color("737f80"), 4.0)
	draw_line(Vector2(20.0, -14.0), Vector2(20.0, -67.0), Color("737f80"), 4.0)
	draw_line(Vector2(-20.0, -67.0), Vector2(20.0, -67.0), Color("737f80"), 4.0)
	if nearby_player != null and is_instance_valid(nearby_player):
		draw_rect(Rect2(-13.0, -92.0, 26.0, 21.0), Color("e9d57a"))
		draw_string(ThemeDB.fallback_font, Vector2(-5.0, -77.0), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("26313a"))


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("players") and body is Player:
		nearby_player = body
		queue_redraw()


func _on_body_exited(body: Node2D) -> void:
	if body == nearby_player:
		nearby_player = null
		queue_redraw()


func _rescue() -> void:
	if is_rescued or not is_instance_valid(nearby_player):
		return
	is_rescued = true
	nearby_player.apply_pickup(reward_type, reward_amount)
	rescued.emit(self, reward_type, reward_amount)
	queue_free()
