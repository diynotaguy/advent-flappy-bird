extends CharacterBody2D

signal died

var SPEED : float = 300
const FLAP_STRENGTH : float = -600
const GRAVITY : float = 1500

var started : bool = false
var alive : bool = true

@onready var sprite : Node = $Sprite2D

func _physics_process(delta: float) -> void:
	SPEED += 0.5
	if not alive:
		return

	if Input.is_action_just_pressed("jump"):
		velocity.y = FLAP_STRENGTH
		started = true
		
	if not started:
		return

	velocity.x = SPEED
	velocity.y += GRAVITY * delta
	#gravity is acceleration due to gravity, so multiplying by time (delta) gives velocity

	move_and_slide()

	sprite.rotation = clampf(velocity.y/1000, -0.5, 0.8)
	
	if get_slide_collision_count() > 0:
		die()
		
func die() -> void:
	alive = false
	died.emit()
