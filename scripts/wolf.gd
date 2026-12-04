extends CharacterBody2D

@export var chase_speed: float = 100.0
@export var jump_velocity: float = -350.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var detection_zone: Area2D = $DetectionZone
@onready var hitbox: Area2D = $Hitbox

var target: Node2D


func _ready() -> void:
	detection_zone.body_entered.connect(_on_detection_zone_body_entered)
	detection_zone.body_exited.connect(_on_detection_zone_body_exited)
	hitbox.body_entered.connect(_on_hitbox_body_entered)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	var horizontal_direction := 0.0
	if is_instance_valid(target):
		var distance_to_target := target.global_position.x - global_position.x
		if absf(distance_to_target) > 4.0:
			horizontal_direction = signf(distance_to_target)

	velocity.x = horizontal_direction * chase_speed
	if horizontal_direction != 0.0:
		sprite.flip_h = horizontal_direction > 0.0

	move_and_slide()

	if is_on_wall() and is_on_floor() and is_instance_valid(target):
		velocity.y = jump_velocity


func _is_player(body: Node2D) -> bool:
	return body.is_in_group(&"player") or body.name == &"Player"


func _on_detection_zone_body_entered(body: Node2D) -> void:
	if _is_player(body):
		target = body


func _on_detection_zone_body_exited(body: Node2D) -> void:
	if body == target:
		target = null


func _on_hitbox_body_entered(body: Node2D) -> void:
	if not _is_player(body):
		return

	if body.has_method("die"):
		body.call_deferred("die")
	elif body.has_method("take_damage"):
		body.call_deferred("take_damage")
	else:
		get_tree().call_deferred("reload_current_scene")
