class_name Player
extends CharacterBody2D

#In order to see values in the editor
# we need to do something like class_name {Name} @export var var_name;
@export var SPEED = 300.0
@export var JUMP_VELOCITY = -400.0
@onready var animated_sprite = $AnimatedSprite2D;


# think about this dir, is there a better way to figure out the way we are looking than passing dir everywher
# look in proper direction
func handle_sprite_direction(dir:float) -> void:
	if dir ==0:
		return
	animated_sprite.flip_h = dir < 0
# play relevant animation
func play_animation(direction: Vector2) -> void:
	# Air state
	if not is_on_floor():
		if direction.y < 0:
			animated_sprite.play("jump")
		else:
			animated_sprite.play("fall")
		return
	# Ground state
	if direction.x == 0:
		animated_sprite.play("idle")
		return 
	animated_sprite.play("run")

func handle_horizontal_movement(direction:float)->void: 
	if not direction:
		#stop
		velocity.x = move_toward(velocity.x, 0, SPEED)
		return
	velocity.x = direction * SPEED

func handle_vertical_movement():
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	handle_vertical_movement()
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	handle_sprite_direction(direction)
	play_animation(Vector2(direction, velocity.y))
	
	handle_horizontal_movement(direction)


	move_and_slide()
