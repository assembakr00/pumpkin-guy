extends CharacterBody2D

const SPEED: float = 300.0
const SWIM_SPEED: float = 150.0
const JUMP_VELOCITY: float = -390.0
const SWIM_UP_SPEED: float = 220.0
const SWIM_SURFACE_GRACE_TIME: float = 0.35
const FALL_GRAVITY_MULTIPLIER: float = 1.5
const SWIM_GRAVITY_MULTIPLIER: float = 0.05
const SLEEP_TIME: float = 7.0
const SLEEP_ANIMATION: StringName = &"sleeping"

@export var map_layers: Array[TileMapLayer] = []

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var inactivity_timer: Timer
var is_sleeping: bool = false
var is_swimming: bool = false
var swim_surface_grace_time: float = 0.0


func _ready() -> void:
	inactivity_timer = Timer.new()
	inactivity_timer.wait_time = SLEEP_TIME
	inactivity_timer.one_shot = true
	inactivity_timer.timeout.connect(_on_inactivity_timeout)
	add_child(inactivity_timer)
	inactivity_timer.start()


func _physics_process(delta: float) -> void:
	var was_swimming := is_swimming
	_update_swimming_state()
	if is_swimming or was_swimming:
		swim_surface_grace_time = SWIM_SURFACE_GRACE_TIME
	else:
		swim_surface_grace_time = maxf(swim_surface_grace_time - delta, 0.0)
	var can_swim := is_swimming or swim_surface_grace_time > 0.0

	if not is_on_floor():
		var gravity_multiplier := FALL_GRAVITY_MULTIPLIER if velocity.y > 0 else 1.0
		if can_swim:
			gravity_multiplier = SWIM_GRAVITY_MULTIPLIER
		velocity += get_gravity() * gravity_multiplier * delta

	var direction := Input.get_axis("move_left", "move_right")
	var has_input := direction != 0 or Input.is_action_pressed("jump")
	if has_input:
		is_sleeping = false
		inactivity_timer.start()

	if can_swim and Input.is_action_pressed("jump"):
		velocity.y = -SWIM_UP_SPEED
	elif Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var movement_speed := SWIM_SPEED if can_swim else SPEED
	if direction != 0:
		velocity.x = direction * movement_speed
		animated_sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, movement_speed)

	if not is_on_floor():
		if velocity.y < 0:
			_play_animation(&"jump")
		elif animated_sprite.sprite_frames.has_animation(&"fall"):
			_play_animation(&"fall")
		else:
			_play_animation(&"jump")
	elif not is_sleeping:
		if direction != 0:
			_play_animation(&"run")
		else:
			_play_animation(&"idle")

	move_and_slide()


func _update_swimming_state() -> void:
	is_swimming = false

	
	for layer in map_layers:
		if layer == null:
			continue

		var tile_pos := layer.local_to_map(layer.to_local(global_position))
		var tile_data := layer.get_cell_tile_data(tile_pos)
		if tile_data != null and tile_data.get_custom_data(&"is_water") == true:
			is_swimming = true
			break


func _play_animation(animation_name: StringName) -> void:
	if animated_sprite.animation != animation_name:
		animated_sprite.play(animation_name)


func _on_inactivity_timeout() -> void:
	if is_on_floor() and velocity.x == 0 and animated_sprite.sprite_frames.has_animation(SLEEP_ANIMATION):
		is_sleeping = true
		animated_sprite.play(SLEEP_ANIMATION)
