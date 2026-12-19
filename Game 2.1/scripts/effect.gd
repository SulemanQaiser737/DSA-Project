extends Node2D
## Reusable muzzle flashes, hit sparks, and explosion particles for the effect pool.

var effect_type: String = "spark"
var active: bool = false
var age: float = 0.0
var duration: float = 0.16
var direction: Vector2 = Vector2.RIGHT
var intensity: float = 1.0
var particle_velocities: Array[Vector2] = []


func _ready() -> void:
	visible = false
	set_process(false)


func activate(new_type: String, world_position: Vector2, facing_direction: Vector2, scale_amount: float = 1.0) -> void:
	effect_type = new_type
	global_position = world_position
	direction = facing_direction.normalized() if facing_direction.length_squared() > 0.001 else Vector2.RIGHT
	intensity = maxf(0.1, scale_amount)
	age = 0.0
	active = true
	particle_velocities.clear()
	duration = 0.13 if effect_type == "muzzle" else (0.18 if effect_type == "spark" else 0.34)
	var particle_count: int = 4 if effect_type == "spark" else 14
	for _index in range(particle_count):
		var angle: float = randf_range(0.0, TAU)
		var speed: float = randf_range(65.0, 220.0) * intensity
		particle_velocities.append(Vector2.from_angle(angle) * speed)
	visible = true
	set_process(true)
	queue_redraw()


func deactivate() -> void:
	active = false
	visible = false
	particle_velocities.clear()
	set_process(false)


func _process(delta: float) -> void:
	age += delta
	if age >= duration:
		GamePool.return_effect(self)
		return
	queue_redraw()


func _draw() -> void:
	if not active:
		return
	var progress: float = clampf(age / duration, 0.0, 1.0)
	var fade: float = 1.0 - progress
	match effect_type:
		"muzzle":
			var forward: Vector2 = direction * (19.0 * intensity)
			draw_line(Vector2.ZERO, forward, Color(1.0, 0.8, 0.35, fade), 8.0 * fade, true)
			draw_line(Vector2.ZERO, forward * 0.72, Color(1.0, 0.97, 0.76, fade), 3.5 * fade, true)
			draw_line(Vector2.ZERO, forward.rotated(0.48) * 0.7, Color(1.0, 0.48, 0.18, fade), 3.0 * fade, true)
		"spark":
			for particle_velocity in particle_velocities:
				var trail: Vector2 = particle_velocity * progress * 0.045
				draw_line(trail, trail + particle_velocity.normalized() * 5.0 * fade, Color(1.0, 0.86, 0.46, fade), 2.2, true)
		"explosion":
			var radius: float = (14.0 + 78.0 * progress) * intensity
			draw_circle(Vector2.ZERO, radius, Color(1.0, 0.39, 0.12, 0.3 * fade))
			draw_arc(Vector2.ZERO, radius, 0.0, TAU, 36, Color(1.0, 0.82, 0.34, fade), 5.0 * fade, true)
			draw_circle(Vector2.ZERO, radius * 0.46, Color(1.0, 0.83, 0.38, 0.26 * fade))
			for particle_velocity in particle_velocities:
				var start: Vector2 = particle_velocity * progress * 0.14
				var finish: Vector2 = start + particle_velocity.normalized() * 8.0 * fade
				draw_line(start, finish, Color(1.0, 0.67, 0.29, fade), 2.6 * fade, true)
