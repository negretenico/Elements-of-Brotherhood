class_name StateMachine extends Resource
var cur_state: State
var cur_intent: Intent.State
var player:Player
var states = {
}
func init(p: Player):
	player = p
	states[Intent.State.IDLE]= Idle.new().init(player)
	states[Intent.State.RUN] = Run.new().init(player)
	states[Intent.State.FALL] = Fall.new().init(player)
	states[Intent.State.JUMP] = Jump.new().init(player)

	cur_intent = Intent.State.IDLE
	cur_state = states[cur_intent]
	cur_state.on_enter()
	return self
func transition(new_intent:Intent.State):
	if new_intent == cur_intent:
		return
	cur_state.on_exit()
	cur_intent = new_intent
	cur_state = states[cur_intent]
	cur_state.on_enter()
	
func update(delta):
	var intent = cur_state.update(delta)
	transition(intent)
