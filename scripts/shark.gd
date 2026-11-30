extends Node2D

@export var speed: float = 100.0
@export var wall_check_distance: float = 32.0

var direction: float = 1.0


@onready var sprite: Sprite2D = $Sprite2D
@onready var wall_detector: RayCast2D = $WallDetector


func _ready() -> void:
	_update_facing()


func _physics_process(delta: float) -> void:
	wall_detector.target_position = Vector2(wall_check_distance * direction, 0.0)
	wall_detector.force_raycast_update()
	if wall_detector.is_colliding():
		direction *= -1.0
		_update_facing()

	global_position.x += direction * speed * delta


func _update_facing() -> void:
	sprite.flip_h = direction > 0.0
	wall_detector.target_position = Vector2(wall_check_distance * direction, 0.0)
