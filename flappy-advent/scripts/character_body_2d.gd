extends CharacterBody2D
@onready var world: Node2D = $".."

const SPEED = 300.0
const JUMP_VELOCITY = -400.0
signal died
var alive = true
var started = false
func _physics_process(delta: float) -> void:
	if not alive:
		return
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY
		started = true
	if not started:
		return
	#handle rotations
	rotation = velocity.y/1000
	# moves the bird thing
	velocity.x = SPEED*(1+(global_position.x/10000))
	move_and_slide()
	if get_slide_collision_count() > 0:
		die()
		#move_and_slide keeps count of everything santa bumped into this frame.
		#if that number isn't zero, he hit something

func die() -> void:
	alive = false
	died.emit()
