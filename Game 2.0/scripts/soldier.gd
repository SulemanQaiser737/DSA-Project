extends Enemy
## Patrols its assigned stretch, then stops and fires when the player comes into range.

const BULLET_SCENE: PackedScene = preload("res://scenes/bullet.tscn")

@export var patrol_speed: float = 72.0
@export var sight_range: float = 560.0
@export var fire_interval: float = 1.25

var patrol_min_x: float = 0.0
var patrol_max_x: float = 0.0
var patrol_direction: int = 1
var fire_timer: float = 0.8
var player: CharacterBody2D


func _ready() -> void:
	super._ready()
	enemy_kind = "soldier"
	player = get_tree().get_first_node_in_group("players") as CharacterBody2D
	if patrol_min_x == 0.0 and patrol_max_x == 0.0:
		patrol_min_x = global_position.x - 180.0
		patrol_max_x = global_position.x + 180.0
	visual.queue_redraw()


func set_patrol_bounds(left_x: float, right_x: float) -> void:
	patrol_min_x = left_x
	patrol_max_x = right_x


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group("players") as CharacterBody2D
	var spotted := _player_is_visible()
	if spotted:
		var dx: float = player.global_position.x - global_position.x
		facing = 1 if dx > 0.0 else -1
		velocity.x = 0.0
		fire_timer -= delta
		if fire_timer <= 0.0:
			_fire_at_player()
			fire_timer = fire_interval
	else:
		if global_position.x <= patrol_min_x:
			patrol_direction = 1
		elif global_position.x >= patrol_max_x:
			patrol_direction = -1
		facing = patrol_direction
		velocity.x = float(patrol_direction) * patrol_speed
		fire_timer = minf(fire_timer, 0.35)
	super._physics_process(delta)
	visual.queue_redraw()


func _player_is_visible() -> bool:
	return player != null and is_instance_valid(player) \
		and absf(player.global_position.x - global_position.x) <= sight_range \
		and absf(player.global_position.y - global_position.y) <= 150.0


func _fire_at_player() -> void:
	if player == null or not is_instance_valid(player):
		return
	var target := player.global_position + Vector2(0.0, -22.0)
	var origin := global_position + Vector2(float(facing) * 18.0, -23.0)
	var bullet := BULLET_SCENE.instantiate() as Area2D
	bullet.set("faction", "enemy")
	bullet.set("direction", (target - origin).normalized())
	get_tree().current_scene.add_child(bullet)
	bullet.global_position = origin
