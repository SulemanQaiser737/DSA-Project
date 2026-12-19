class_name Checkpoint
extends Area2D
## Stores a player's forward checkpoint when they enter its trigger.

signal activated(checkpoint: Node2D)

var is_active: bool = false


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	body_entered.connect(_on_body_entered)


func _draw() -> void:
	draw_rect(Rect2(-2.0, -72.0, 4.0, 72.0), Color("d4d7c7"))
	draw_rect(Rect2(2.0, -70.0, 30.0, 19.0), Color("f2ca5f") if is_active else Color("617c91"))
	draw_rect(Rect2(-12.0, -3.0, 24.0, 4.0), Color("554536"))


func _on_body_entered(body: Node2D) -> void:
	if is_active or not body.is_in_group("players"):
		return
	is_active = true
	queue_redraw()
	activated.emit(self)
