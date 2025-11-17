class_name Player
extends CharacterBody2D

#In order to see values in the editor
# we need to do something like class_name {Name} @export var var_name;
@export var stats = Stats.new()
@onready var animated_sprite = $AnimatedSprite2D;
var player_state_machine = StateMachine.new()
func _init() -> void:
	player_state_machine.register_action(StateMachine.PlayerState.ATTACK,handle_attack)
	player_state_machine.register_action(StateMachine.PlayerState.CROUCH,handle_crouch)
	player_state_machine.register_action(StateMachine.PlayerState.JUMP,handle_jump)
#Actions that will be associated to states
func handle_attack() -> void:
	"""Execute attack action - stops movement and plays attack animation"""
	stop_h_movement()
	animated_sprite.play("attack")

func handle_jump() -> void:
	"""Execute jump action - applies upward velocity"""
	velocity.y = stats.jump_speed

func handle_crouch() -> void:
	"""Execute crouch action - stops movement and plays crouch animation"""
	stop_h_movement()
	if not is_current_animation_selected("crouch"):
		animated_sprite.play("crouch")

func update_movement_state(dir):
	
	if not is_on_floor():
		var v_movement_dir = StateMachine.PlayerState.JUMP if velocity.y < 0 else StateMachine.PlayerState.FALL
		if not player_state_machine.should_transition(v_movement_dir): return
		player_state_machine.transition(v_movement_dir)
		return
	var h_movement_dir = StateMachine.PlayerState.IDLE if dir==0 else StateMachine.PlayerState.RUN
	if not player_state_machine.should_transition(h_movement_dir): return
	player_state_machine.transition(h_movement_dir)

func update_movement_animation() -> void:
	"""Update animation based on current state"""
	var anim_map = {
		StateMachine.PlayerState.IDLE: "idle",
		StateMachine.PlayerState.RUN: "run",
		StateMachine.PlayerState.JUMP: "jump",
		StateMachine.PlayerState.FALL: "fall"
	}
	
	var target_anim = anim_map.get(player_state_machine.current_state)
	if target_anim and not is_current_animation_selected(target_anim):
		animated_sprite.play(target_anim)
func stop_h_movement() -> void:
	velocity.x = 0
func handle_horizontal_movement(direction:float)->void: 
	var SPEED = stats.movement_speed
	if not direction:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		return
	velocity.x = direction * SPEED
func handle_sprite_direction(dir:float) -> void:
	if dir ==0:
		return
	animated_sprite.flip_h = dir < 0


func is_current_animation_selected(anim_name:String) -> bool:
	return animated_sprite.animation == anim_name

func is_current_animation_finished(animation_name:String) -> bool:
	if not is_current_animation_selected(animation_name):
		return false
	var last_frame = animated_sprite.sprite_frames.get_frame_count(animation_name) - 1
	return animated_sprite.frame >= last_frame

func _input(_event):
	if Input.is_action_just_pressed("attack"):
		player_state_machine.transition(StateMachine.PlayerState.ATTACK)
	if Input.is_action_just_pressed("crouch") and is_on_floor():
		player_state_machine.transition(StateMachine.PlayerState.CROUCH)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		player_state_machine.transition(StateMachine.PlayerState.JUMP)


func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction = Input.get_axis("move_left","move_right")
	match player_state_machine.current_state:
		StateMachine.PlayerState.ATTACK:
			if is_current_animation_finished("attack"):
				player_state_machine.transition(StateMachine.PlayerState.IDLE)
		StateMachine.PlayerState.CROUCH:
			stop_h_movement()
			if is_current_animation_finished("crouch"):
				animated_sprite.pause()
			if not Input.is_action_pressed("crouch"):
				animated_sprite.play()  # Resume animation playback
				player_state_machine.transition(StateMachine.PlayerState.IDLE)
		_:	
			handle_horizontal_movement(direction)
			handle_sprite_direction(direction)
			update_movement_state(direction)
			update_movement_animation()
	move_and_slide()
