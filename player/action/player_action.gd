class_name PlayerActions
extends Resource

## Handles all player action logic (attack, crouch, jump, etc.)
## Separated from movement for better organization and extensibility

var player: CharacterBody2D
var animated_sprite: AnimatedSprite2D
var stats: Stats

func _init(p_player: CharacterBody2D, p_sprite: AnimatedSprite2D, p_stats: Stats) -> void:
	player = p_player
	animated_sprite = p_sprite
	stats = p_stats

# ============================================================================
# ACTION HANDLERS
# ============================================================================

func handle_attack() -> void:
	"""Execute attack action - stops movement and plays attack animation"""
	player.velocity.x = 0
	animated_sprite.play("attack")

func handle_jump() -> void:
	"""Execute jump action - applies upward velocity"""
	player.velocity.y = stats.jump_speed

func handle_crouch() -> void:
	"""Execute crouch action - stops movement and plays crouch animation"""
	player.velocity.x = 0
	if not is_current_animation_selected("crouch"):
		animated_sprite.play("crouch")

# ============================================================================
# ACTION STATE PROCESSING
# ============================================================================

func process_attack_state() -> bool:
	"""Process attack state logic. Returns true if state should end"""
	return is_current_animation_finished("attack")

func process_crouch_state() -> bool:
	"""Process crouch state logic. Returns true if state should end"""
	player.velocity.x = 0
	
	# Transition to crouch_idle loop after crouch animation finishes
	if is_current_animation_finished("crouch") and not is_current_animation_selected("crouch_idle"):
		animated_sprite.play("crouch_idle")
	
	# Exit crouch when button released
	if not Input.is_action_pressed("crouch"):
		return true
	
	return false

# ============================================================================
# ANIMATION HELPERS
# ============================================================================

func is_current_animation_selected(anim_name: String) -> bool:
	"""Check if the given animation is currently playing"""
	return animated_sprite.animation == anim_name

func is_current_animation_finished(animation_name: String) -> bool:
	"""Check if the specified animation has completed"""
	if not is_current_animation_selected(animation_name):
		return false
	
	var last_frame = animated_sprite.sprite_frames.get_frame_count(animation_name) - 1
	return animated_sprite.frame >= last_frame
