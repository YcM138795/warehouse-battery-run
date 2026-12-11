class_name WarehousePlayer
extends CharacterBody2D

@export var move_speed: float = 270.0
@export var jump_speed: float = 535.0
@export var gravity: float = 1250.0 #重力加速度
@export var fall_limit_y: float = 780.0
@export var intro_jump_speeds: Array[float] = [300.0, 360.0]

var intro_playing: bool = false
var intro_jumps_started: int = 0
var intro_jumps_total: int = 0
var move_input: float = 0.0
var physics_delta: float = 0.0
var fall_count: int = 0

var _spawn_position: Vector2
var _pending_intro_jumps: Array[float] = []

@onready var _sprite: Sprite2D = $Sprite


func _ready() -> void:
	_spawn_position = global_position
	# 遍历检查器配置，生成本次入场的起跳队列。
	for speed in intro_jump_speeds:
		if speed > 0.0:
			_pending_intro_jumps.append(speed)
	intro_jumps_total = _pending_intro_jumps.size()
	intro_playing = intro_jumps_total > 0


func _physics_process(delta: float) -> void:
	physics_delta = delta
	if Input.is_action_just_pressed(&"reset_position"):
		_return_to_spawn()
		return

	# 每个物理步把重力换算成速度增量，移动由 move_and_slide() 处理。
	velocity.y += gravity * delta
	if intro_playing and is_on_floor():
		if _pending_intro_jumps.is_empty():
			intro_playing = false
		else:
			var launch_speed: float = _pending_intro_jumps.pop_front()
			velocity.y = -launch_speed
			intro_jumps_started += 1

	move_input = 0.0
	if not intro_playing:
		move_input = Input.get_axis(&"move_left", &"move_right")
		if is_on_floor() and Input.is_action_just_pressed(&"jump"):
			velocity.y = -jump_speed
	velocity.x = move_input * move_speed
	if not is_zero_approx(move_input):
		_sprite.flip_h = move_input < 0.0
	move_and_slide()

	if global_position.y >= fall_limit_y:
		fall_count += 1
		_return_to_spawn()


func _return_to_spawn() -> void:
	global_position = _spawn_position
	velocity = Vector2.ZERO
	move_input = 0.0
	_sprite.flip_h = false
