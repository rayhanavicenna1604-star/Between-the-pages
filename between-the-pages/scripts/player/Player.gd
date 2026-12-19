extends CharacterBody3D
## The Wanderer: four-direction movement on the X/Z plane, relative to the camera.
## Only gameplay logic lives here; the visible placeholder is a separate child node.

## Top walking speed in units per second.
@export var move_speed: float = 5.0

## How quickly the player reaches top speed (units per second, per second).
@export var acceleration: float = 30.0

## How quickly the player stops when no key is held.
@export var deceleration: float = 40.0

## Downward pull, so the player rests on the ground instead of floating.
@export var gravity: float = 20.0


func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var target_velocity := _camera_relative_direction(input) * move_speed

	# Speed up while a key is held, slow down when released.
	var rate := acceleration if input != Vector2.ZERO else deceleration
	var horizontal := Vector3(velocity.x, 0.0, velocity.z).move_toward(target_velocity, rate * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z

	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y -= gravity * delta

	move_and_slide()


## Turns the input into a world direction that matches what the player sees:
## "up" always moves toward the top of the screen, whatever way the camera faces.
func _camera_relative_direction(input: Vector2) -> Vector3:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return Vector3(input.x, 0.0, input.y)

	var right := camera.global_basis.x
	right.y = 0.0
	right = right.normalized()

	var forward := -camera.global_basis.z
	forward.y = 0.0
	forward = forward.normalized()

	return right * input.x + forward * -input.y
