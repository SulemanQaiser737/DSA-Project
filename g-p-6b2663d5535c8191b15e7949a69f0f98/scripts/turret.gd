extends Enemy
## A stationary gun emplacement that tracks and fires at the player.

@export var sight_range: float = 820.0
@export var fire_interval: float = 1.05

var player: CharacterBody2D
var fire_timer: float = 0.7


func _ready() -> void:
	max_health = 4
	super._ready()
	enemy_kind = "turret"
	player = get_tree().get_first_node_in_group("players") as CharacterBody2D
	visual.queue_redraw()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("players") as CharacterBody2D
	velocity.x = 0.0
	if player != null and is_instance_valid(player):
		var target := player.global_position + Vector2(0.0, -22.0)
		var origin := global_position + Vector2(0.0, -28.0)
		var to_player: Vector2 = target - origin
		if to_player.length() <= sight_range:
			aim_direction = to_player.normalized()
			facing = 1 if aim_direction.x >= 0.0 else -1
			fire_timer -= delta
			if fire_timer <= 0.0:
				_fire(origin, aim_direction)
				fire_timer = fire_interval
	super._physics_process(delta)
	visual.queue_redraw()


func _fire(origin: Vector2, direction: Vector2) -> void:
	GamePool.spawn_bullet(origin, direction, "enemy", "enemy", 1, 1400.0, 0, 760.0)
	GamePool.spawn_effect("muzzle", origin, direction, 0.5)
	AudioManager.play_sfx("shoot")
