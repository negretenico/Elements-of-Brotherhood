class_name State extends Resource
var player:Player
func init(pplayer:Player):
	player=pplayer
	return self
func on_enter():
	pass
func on_exit():
	pass
func update(_delta_t:float) -> Intent.State:
	return Intent.State.IDLE
