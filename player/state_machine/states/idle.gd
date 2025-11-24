class_name Idle extends State
var movement_handler = MovementHandler.new()

func on_enter():
	player.animated_sprite.play("idle")
	player.velocity.x = move_toward(player.velocity.x, 0, player.stats.movement_speed)
func on_exit():
	player.animated_sprite.stop()
func update(delta):
	if player.player_wants_to_jump and player.is_on_floor():
		player.player_wants_to_jump = false
		return Intent.State.JUMP
	movement_handler.apply_gravity(player,delta)
	var axis = Input.get_axis("move_left", "move_right")
	return Intent.State.IDLE if axis==0 else Intent.State.RUN
