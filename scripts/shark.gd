extends CharacterBody2D

const SPEED: float = 100.0

var direction: float = 1.0


@onready var sprite: Sprite2D = $Sprite2D


func _physics_process(delta: float) -> void:
	velocity.x = direction * SPEED
	if not is_on_floor():
		velocity.y += get_gravity().y * delta

	move_and_slide()

	if is_on_wall():
		direction *= -1.0
		sprite.flip_h = direction < 0
