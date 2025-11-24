class_name Jump
extends State
var movement_handler = MovementHandler.new()

func on_enter():
	player.animated_sprite.play("jump")
	player.velocity.y = player.stats.jump_speed

func on_exit():
	player.animated_sprite.stop()

func update(delta):
	# After applying initial jump velocity, gravity kicks in
	movement_handler.apply_gravity(player,delta)
	movement_handler.in_air_movement(player)
	if player.velocity.y > 0 and not player.is_on_floor():
		return Intent.State.FALL
	if player.is_on_floor():
		return movement_handler.on_ground_movement(player)
	return Intent.State.JUMP
