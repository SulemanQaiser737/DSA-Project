extends Enemy
## Runs toward the player once it gets close enough.

@export var charge_speed: float = 210.0
@export var wake_range: float = 760.0

var player: CharacterBody2D


func _ready() -> void:
	max_health = 3
	super._ready()
	enemy_kind = "charger"
	player = get_tree().get_first_node_in_group("players") as CharacterBody2D
	visual.queue_redraw()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("players") as CharacterBody2D
	if player != null and is_instance_valid(player):
		var dx: float = player.global_position.x - global_position.x
		var dy: float = absf(player.global_position.y - global_position.y)
		if absf(dx) <= wake_range and dy < 180.0:
			facing = 1 if dx > 0.0 else -1
			velocity.x = float(facing) * charge_speed
		else:
			velocity.x = 0.0
	super._physics_process(delta)
	visual.queue_redraw()
