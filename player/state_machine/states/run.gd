class_name Run
extends State
var movement_handler = MovementHandler.new()
func on_enter():
	player.animated_sprite.play("run")

func on_exit():
	player.animated_sprite.stop()

func update(delta):
	if player.player_wants_to_jump and player.is_on_floor():
		player.player_wants_to_jump = false
		return Intent.State.JUMP
	movement_handler.apply_gravity(player,delta)
	return movement_handler.on_ground_movement(player)
