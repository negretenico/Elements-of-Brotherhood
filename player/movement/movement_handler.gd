class_name  MovementHandler extends Resource 

func on_ground_movement(player:Player) -> Intent.State:
	var axis = Input.get_axis("move_left", "move_right")
	player.velocity.x = axis * player.stats.movement_speed
	if axis ==0:
		return Intent.State.IDLE 
	player.animated_sprite.flip_h = axis < 0
	return Intent.State.RUN
func in_air_movement(player:Player) -> void:
	var axis = Input.get_axis("move_left", "move_right")
	player.velocity.x = axis * player.stats.movement_speed
func apply_gravity(player:Player,delta:float) -> void:
	player.velocity += player.get_gravity() * delta
