extends Node2D
## Prewarms and reuses bullets and short-lived visual effects instead of freeing them.

const BULLET_SCENE: PackedScene = preload("res://scenes/bullet.tscn")
const EFFECT_SCENE: PackedScene = preload("res://scenes/effect.tscn")
const BULLET_PREWARM: int = 40
const BULLET_LIMIT: int = 96
const EFFECT_PREWARM: int = 32
const EFFECT_LIMIT: int = 72

var _bullets: Array[Area2D] = []
var _effects: Array[Node2D] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	for _index in range(BULLET_PREWARM):
		_bullets.append(_create_bullet())
	for _index in range(EFFECT_PREWARM):
		_effects.append(_create_effect())
	get_tree().scene_changed.connect(_on_scene_changed)


func spawn_bullet(origin: Vector2, shot_direction: Vector2, faction: String, style: String, damage: int, max_distance: float, pierces: int = 0, speed: float = 820.0) -> Area2D:
	var bullet: Area2D = _take_bullet()
	if bullet == null:
		return null
	bullet.call("activate", origin, shot_direction, faction, style, damage, max_distance, pierces, speed)
	if faction == "player":
		spawn_effect("muzzle", origin, shot_direction, 0.75)
	return bullet


func return_bullet(bullet: Area2D) -> void:
	if is_instance_valid(bullet):
		bullet.call("deactivate")


func spawn_effect(effect_type: String, world_position: Vector2, facing_direction: Vector2 = Vector2.RIGHT, scale_amount: float = 1.0) -> Node2D:
	var effect: Node2D = _take_effect()
	if effect == null:
		return null
	effect.call("activate", effect_type, world_position, facing_direction, scale_amount)
	return effect


func return_effect(effect: Node2D) -> void:
	if is_instance_valid(effect):
		effect.call("deactivate")


func clear_active_objects() -> void:
	for bullet in _bullets:
		if is_instance_valid(bullet) and bool(bullet.get("active")):
			bullet.call("deactivate")
	for effect in _effects:
		if is_instance_valid(effect) and bool(effect.get("active")):
			effect.call("deactivate")


func _take_bullet() -> Area2D:
	for bullet in _bullets:
		if is_instance_valid(bullet) and not bool(bullet.get("active")):
			return bullet
	if _bullets.size() >= BULLET_LIMIT:
		return null
	var created_bullet: Area2D = _create_bullet()
	_bullets.append(created_bullet)
	return created_bullet


func _take_effect() -> Node2D:
	for effect in _effects:
		if is_instance_valid(effect) and not bool(effect.get("active")):
			return effect
	if _effects.size() >= EFFECT_LIMIT:
		return null
	var created_effect: Node2D = _create_effect()
	_effects.append(created_effect)
	return created_effect


func _create_bullet() -> Area2D:
	var bullet: Area2D = BULLET_SCENE.instantiate() as Area2D
	add_child(bullet)
	bullet.call("deactivate")
	return bullet


func _create_effect() -> Node2D:
	var effect: Node2D = EFFECT_SCENE.instantiate() as Node2D
	add_child(effect)
	effect.call("deactivate")
	return effect


func _on_scene_changed(_new_scene: Node) -> void:
	clear_active_objects()
