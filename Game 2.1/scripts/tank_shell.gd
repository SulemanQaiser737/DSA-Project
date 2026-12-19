class_name TankShell
extends Area2D
## Straight-flying cannon shell that bursts on impact and damages an area.

signal exploded(impact_position: Vector2)

const SPEED: float = 760.0
const MAX_DISTANCE: float = 1700.0
const BLAST_RADIUS: float = 112.0
const BLAST_DAMAGE: int = 5

var direction: Vector2 = Vector2.RIGHT
var distance_travelled: float = 0.0
var is_exploded: bool = false
var explosion_age: float = 0.0


func _ready() -> void:
	collision_layer = 8
	collision_mask = 5
	body_entered.connect(_on_body_entered)
	$VisibleOnScreenNotifier2D.screen_exited.connect(queue_free)


func launch(fire_direction: Vector2) -> void:
	direction = fire_direction.normalized()
	rotation = direction.angle()


func _physics_process(delta: float) -> void:
	if is_exploded:
		explosion_age += delta
		queue_redraw()
		if explosion_age >= 0.2:
			queue_free()
		return
	var step: Vector2 = direction * SPEED * delta
	global_position += step
	distance_travelled += step.length()
	if distance_travelled >= MAX_DISTANCE:
		_explode()


func _on_body_entered(_body: Node2D) -> void:
	_explode()


func _explode() -> void:
	if is_exploded:
		return
	is_exploded = true
	collision_layer = 0
	collision_mask = 0
	$CollisionShape2D.set_deferred("disabled", true)
	for group_name in ["enemies", "destructibles"]:
		for target in get_tree().get_nodes_in_group(group_name):
			if target is Node2D and target.global_position.distance_to(global_position) <= BLAST_RADIUS:
				if target.has_method("take_damage"):
					target.call("take_damage", BLAST_DAMAGE, global_position)
	GamePool.spawn_effect("explosion", global_position, Vector2.RIGHT, 1.0)
	AudioManager.play_sfx("explosion")
	var scene: Node = get_tree().current_scene
	if scene != null and scene.has_method("request_camera_shake"):
		scene.call("request_camera_shake", 9.0, 0.24)
	exploded.emit(global_position)
	queue_redraw()


func _draw() -> void:
	if is_exploded:
		var amount: float = clampf(explosion_age / 0.2, 0.0, 1.0)
		var radius: float = lerpf(18.0, BLAST_RADIUS, amount)
		draw_circle(Vector2.ZERO, radius, Color(1.0, 0.55, 0.17, 0.22 * (1.0 - amount)))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, Color("ffcf71"), 5.0, false)
	else:
		draw_circle(Vector2.ZERO, 9.0, Color("303b3d"))
		draw_circle(Vector2(-2.0, -2.0), 3.0, Color("d3d6b0"))
