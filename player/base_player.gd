class_name Player
extends CharacterBody2D


@export var stats: Stats = Stats.new()
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
var fsm: StateMachine
var player_wants_to_jump = false
func _ready():
	fsm = StateMachine.new().init(self)

func _input(_event)->void:
	if Input.is_action_just_pressed("jump"):
		player_wants_to_jump = true
func _physics_process(delta: float) -> void:
	fsm.update(delta)
	move_and_slide()
