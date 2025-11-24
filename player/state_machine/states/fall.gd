class_name Fall
extends State
var movement_handler = MovementHandler.new()

func on_enter():
	player.animated_sprite.play("fall")

func on_exit():
	player.animated_sprite.stop()

func update(delta):
	movement_handler.apply_gravity(player,delta)
	if player.is_on_floor():
		return movement_handler.on_ground_movement(player)
	movement_handler.in_air_movement(player)
	return  Intent.State.FALL
