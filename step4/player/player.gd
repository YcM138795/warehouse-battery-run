# 注册全局类名，供电池/陷阱/出口用 `body is WarehousePlayer` 判断是不是机器人
class_name WarehousePlayer
extends CharacterBody2D

signal fell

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
var _damage_flash: Tween

@onready var _sprite: Sprite2D = $Sprite
@onready var _animation: AnimationPlayer = $Motion


func _ready() -> void:
	_spawn_position = global_position
	# 遍历检查器配置，生成本次入场的起跳队列。
	for speed in intro_jump_speeds:
		if speed > 0.0:
			_pending_intro_jumps.append(speed)
	intro_jumps_total = _pending_intro_jumps.size()
	intro_playing = intro_jumps_total > 0
	_animation.play(&"idle")


# 引擎内置回调：按固定物理步频（默认 60Hz）执行移动、重力与碰撞
func _physics_process(delta: float) -> void:
	physics_delta = delta
	# 每个物理步把重力换算成速度增量，移动由 move_and_slide() 处理。
	velocity.y += gravity * delta
	if intro_playing and is_on_floor():
		if _pending_intro_jumps.is_empty():
			intro_playing = false
		else:
			# 从队列头部取出下一次入场起跳速度（向上为负 Y）
			var launch_speed: float = _pending_intro_jumps.pop_front()
			velocity.y = -launch_speed
			intro_jumps_started += 1

	move_input = 0.0
	if not intro_playing:
		# get_axis 会把左右两键合成为 -1.0 ~ 1.0 的方向值
		move_input = Input.get_axis(&"move_left", &"move_right")
		if is_on_floor() and Input.is_action_just_pressed(&"jump"):
			velocity.y = -jump_speed
	velocity.x = move_input * move_speed
	# 有水平输入时，按朝向翻转贴图（is_zero_approx 用来安全判断浮点数是否接近 0）
	if not is_zero_approx(move_input):
		_sprite.flip_h = move_input < 0.0
	move_and_slide()
	_animate_motion()

	if global_position.y >= fall_limit_y:
		fall_count += 1
		fell.emit()


func respawn() -> void:
	global_position = _spawn_position
	velocity = Vector2.ZERO
	move_input = 0.0
	_sprite.flip_h = false
	if _damage_flash and _damage_flash.is_valid():
		_damage_flash.kill()
	_sprite.modulate = Color.WHITE
	_animation.stop()
	_animation.play(&"idle")


func flash_damage() -> void:
	# 连续受伤时先掐掉未播完的旧补间，防止染色动画冲突
	if _damage_flash and _damage_flash.is_valid():
		_damage_flash.kill()
	# 先瞬间染成亮红，再用补间动画在 0.38 秒内褪回纯白（Color.WHITE 代表贴图原色）
	_sprite.modulate = Color(1.0, 0.27, 0.19)
	_damage_flash = create_tween()
	_damage_flash.tween_property(_sprite, "modulate", Color.WHITE, 0.38)


# 根据当前在空中还是地面移动，切换 AnimationPlayer 中的对应姿态动画
func _animate_motion() -> void:
	var pose := &"idle"
	if not is_on_floor():
		pose = &"rise" if velocity.y < 0.0 else &"fall"
	# 用 get_real_velocity() 取碰撞后的真实速度，顶墙原地按方向键时不会误播走路动画
	elif absf(get_real_velocity().x) > 5.0:
		pose = &"walk"
	if _animation.current_animation != pose:
		# 第二个参数 0.08 表示用 0.08 秒做动作衔接过渡
		_animation.play(pose, 0.08)
