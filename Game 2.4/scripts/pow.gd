class_name RescuablePOW
extends Area2D
## A prisoner who can be freed with the interact key to give a reward.

signal rescued(pow: RescuablePOW, reward_type: String, amount: int)

@export var reward_type: String = "score"
@export var reward_amount: int = 750

var nearby_player: Player
var is_rescued: bool = false

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var interact_prompt: Label = $InteractPrompt


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	animated_sprite.play(&"idle")
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if is_rescued or nearby_player == null or not is_instance_valid(nearby_player):
		return
	if Input.is_action_just_pressed("interact"):
		_rescue()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("players") and body is Player:
		nearby_player = body
		interact_prompt.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body == nearby_player:
		nearby_player = null
		interact_prompt.visible = false


func _rescue() -> void:
	if is_rescued or not is_instance_valid(nearby_player):
		return
	is_rescued = true
	nearby_player.apply_pickup(reward_type, reward_amount)
	rescued.emit(self, reward_type, reward_amount)
	queue_free()
