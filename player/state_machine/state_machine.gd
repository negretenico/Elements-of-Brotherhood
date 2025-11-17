class_name StateMachine
extends Resource
enum PlayerState { IDLE, RUN, JUMP, FALL, CROUCH, ATTACK }
var current_state : PlayerState = PlayerState.IDLE
var debug_print_func = func() : print("ACTION NOT REGISTERED")
var actions:Dictionary[PlayerState,Callable] = {}
func transition(new_state:PlayerState):
	if current_state==new_state:
		return 
	current_state =new_state
	actions.get(current_state, debug_print_func).call()
func register_action(new_state:PlayerState, callback:Callable):
	if(actions.has(new_state)):
		print("State %s is already registered"%[new_state])
	actions[new_state] = callback
func run_action(state:PlayerState):
	if(!actions.has(state)):
		debug_print_func.call()
		return
	actions.get(state).call()
func force_idle():
	current_state= PlayerState.IDLE
	run_action(PlayerState.IDLE)
func should_transition(next_state:PlayerState) -> bool:
	return  next_state != current_state
