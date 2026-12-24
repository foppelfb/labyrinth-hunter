extends CharacterBody3D
## First-person body: walking, running and looking around.

const EYE_HEIGHT := 1.6
const RADIUS := 0.35
const LOOK_SPEED := 0.0025

var config
var camera := Camera3D.new()
var moving := false
var running := false
var look_sensitivity := 1.0


func setup(p_config) -> void:
	config = p_config
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var capsule := CapsuleShape3D.new()
	capsule.radius = RADIUS
	capsule.height = 1.8
	var shape := CollisionShape3D.new()
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)
	camera.position.y = EYE_HEIGHT
	add_child(camera)


func look(relative: Vector2) -> void:
	var speed := LOOK_SPEED * look_sensitivity
	rotation.y -= relative.x * speed
	camera.rotation.x = clampf(camera.rotation.x - relative.y * speed, -1.5, 1.5)


## `input` is x = strafe right, y = backward.
func step(input: Vector2, run: bool) -> void:
	var speed: float = config.run_speed if run else config.walk_speed
	velocity = (basis * Vector3(input.x, 0, input.y)).normalized() * speed
	var before := position
	move_and_slide()
	position.y = 0
	moving = position.distance_to(before) > 0.005
	running = run and moving
