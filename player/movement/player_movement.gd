class_name PlayerMovement
extends Resource

var player: CharacterBody2D
var animated_sprite: AnimatedSprite2D
var stats: Stats
var state_machine: StateMachine


func _init(p_player: CharacterBody2D, p_sprite: AnimatedSprite2D, p_stats: Stats, p_state_machine: StateMachine) -> void:
	player = p_player
	animated_sprite = p_sprite
	stats = p_stats
	state_machine = p_state_machine


func handle_horizontal_movement(direction: float) -> void:
	"""Apply horizontal movement based on input direction"""
	if direction == 0:
		player.velocity.x = move_toward(player.velocity.x, 0, stats.movement_speed)
	else:
		player.velocity.x = direction * stats.movement_speed

func handle_sprite_direction(direction: float) -> void:
	"""Flip sprite based on movement direction"""
	if direction != 0:
		animated_sprite.flip_h = direction < 0

# ============================================================================
# STATE MANAGEMENT
# ============================================================================

func update_movement_state(direction: float) -> void:
	"""Determine and transition to appropriate movement state based on current conditions"""
	# Airborne states take priority
	if not player.is_on_floor():
		var air_state = StateMachine.PlayerState.JUMP if player.velocity.y < 0 else StateMachine.PlayerState.FALL
		if state_machine.should_transition(air_state):
			state_machine.transition(air_state)
		return
	
	# Ground states
	var ground_state = StateMachine.PlayerState.IDLE if direction == 0 else StateMachine.PlayerState.RUN
	if state_machine.should_transition(ground_state):
		state_machine.transition(ground_state)

func update_movement_animation() -> void:
	"""Update animation based on current state"""
	var anim_map = {
		StateMachine.PlayerState.IDLE: "idle",
		StateMachine.PlayerState.RUN: "run",
		StateMachine.PlayerState.JUMP: "jump",
		StateMachine.PlayerState.FALL: "fall"
	}
	
	var target_anim = anim_map.get(state_machine.current_state)
	if target_anim and animated_sprite.animation != target_anim:
		animated_sprite.play(target_anim)

# ============================================================================
# MOVEMENT STATE PROCESSING
# ============================================================================

func process_movement(direction: float) -> void:
	handle_horizontal_movement(direction)
	handle_sprite_direction(direction)
	update_movement_state(direction)
	update_movement_animation()
