class_name Player
extends CharacterBody2D

## Main player controller - delegates to movement and action handlers
## Acts as coordinator between state machine, movement, and actions

@export var stats: Stats = Stats.new()
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

var player_state_machine: StateMachine = StateMachine.new()
var movement_handler: PlayerMovement
var action_handler: PlayerActions

func _ready() -> void:
	# Initialize handlers after node is ready and animated_sprite exists
	movement_handler = PlayerMovement.new(self, animated_sprite, stats, player_state_machine)
	action_handler = PlayerActions.new(self, animated_sprite, stats)
	_register_state_actions()

func _register_state_actions() -> void:
	"""Register all state-specific actions with the state machine"""
	player_state_machine.register_action(StateMachine.PlayerState.ATTACK, action_handler.handle_attack)
	player_state_machine.register_action(StateMachine.PlayerState.CROUCH, action_handler.handle_crouch)
	player_state_machine.register_action(StateMachine.PlayerState.JUMP, action_handler.handle_jump)

# ============================================================================
# INPUT HANDLING
# ============================================================================

func _input(_event: InputEvent) -> void:
	"""Handle discrete input actions (attack, crouch, jump)"""
	if Input.is_action_just_pressed("attack"):
		player_state_machine.transition(StateMachine.PlayerState.ATTACK)
		return
	
	if Input.is_action_just_pressed("crouch") and is_on_floor():
		player_state_machine.transition(StateMachine.PlayerState.CROUCH)
		return
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		player_state_machine.transition(StateMachine.PlayerState.JUMP)

# ============================================================================
# PHYSICS PROCESS
# ============================================================================

func _physics_process(delta: float) -> void:
	"""Main physics update loop"""
	# Apply gravity when airborne
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	# Get horizontal input
	var direction = Input.get_axis("move_left", "move_right")
	
	# Process current state
	match player_state_machine.current_state:
		StateMachine.PlayerState.ATTACK:
			if action_handler.process_attack_state():
				player_state_machine.transition(StateMachine.PlayerState.IDLE)
		
		StateMachine.PlayerState.CROUCH:
			if action_handler.process_crouch_state():
				player_state_machine.transition(StateMachine.PlayerState.IDLE)
		
		_: # Default movement states (idle, run, jump, fall)
			movement_handler.process_movement(direction)
	
	move_and_slide()
