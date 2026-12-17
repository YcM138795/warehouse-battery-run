extends Node2D

signal score_changed(score: int)
signal health_changed(health: int, maximum: int)
signal batteries_changed(count: int, total: int)
signal game_over(won: bool, reason: String, count: int, total: int, score: int)

const MAIN_MENU := "res://menu/main_menu.tscn"
const RoundState := preload("res://round_state.gd")
# preload 在脚本加载时就预先把特效场景读进内存，避免拾取瞬间卡顿
const PICKUP_BURST := preload("res://effects/pickup_burst.tscn")

var _round := RoundState.new()

@onready var player: WarehousePlayer = $Player
@onready var hud = $HUD
@onready var batteries := $Batteries.get_children()
@onready var gate = $Exit
@onready var protection: Timer = $Protection


# 引擎内置回调：关卡节点及其子节点都就绪后自动运行一次，负责统一连信号并开局
func _ready() -> void:
	for battery in batteries:
		# .bind(battery) 会在原有参数 points 后面额外附带当前这节电池，方便取它的坐标播特效
		battery.collected.connect(_collect.bind(battery))
	for hazard in $Hazards.get_children():
		hazard.damage_requested.connect(_damage)
	player.fell.connect(_finish.bind(false, "机器人掉出平台"))
	gate.reached.connect(_try_exit)
	health_changed.connect(hud.show_health)
	score_changed.connect(hud.show_score)
	batteries_changed.connect(hud.show_batteries)
	batteries_changed.connect(gate.update_power)
	game_over.connect(hud.show_result)
	hud.restart_requested.connect(_start_round)
	hud.menu_requested.connect(_return_to_menu)
	protection.timeout.connect(_end_protection)
	_start_round()


# 引擎内置回调：监听未被 UI 消费的按键；暂停时关卡冻结，这里不会响应
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"reset_position"):
		_start_round()
		# 标记按键已消费，阻止继续传给其他节点
		get_viewport().set_input_as_handled()


func _start_round() -> void:
	_round.reset(batteries.size())
	protection.stop()
	player.modulate.a = 1.0
	player.fall_count = 0
	player.respawn()
	player.set_physics_process(true)
	$PickupSound.stop()
	$DamageSound.stop()
	$GateSound.stop()
	# 清掉上一局残留的粒子特效节点（queue_free 会在本帧末尾安全销毁节点）
	for effect in $Effects.get_children():
		effect.queue_free()
	for battery in batteries:
		battery.show()
	hud.begin_round()
	health_changed.emit(_round.health, RoundState.MAX_HEALTH)
	_publish_pickup_status()


func _publish_pickup_status() -> void:
	score_changed.emit(_round.score)
	batteries_changed.emit(_round.collected, _round.total_batteries)


func _collect(points: int, battery: Node2D) -> void:
	if _round.finished:
		return
	_round.collect(points)
	# 动态实例化一份拾取特效，挂到 $Effects 下并移到这节电池的位置播放
	var burst := PICKUP_BURST.instantiate()
	$Effects.add_child(burst)
	burst.global_position = battery.global_position
	burst.play(points)
	$PickupSound.play()
	_publish_pickup_status()
	if _round.batteries_remaining() == 0:
		$GateSound.play()
		hud.notify("电池已集齐，前往右侧出口")
	else:
		hud.notify("电池 +1    得分 +%d" % points)


func _damage(amount: int) -> void:
	# 非游玩中，或 2 秒无敌计时器还在倒数时，忽略伤害
	if _round.finished or not protection.is_stopped():
		return
	_round.take_damage(amount)
	health_changed.emit(_round.health, RoundState.MAX_HEALTH)
	$DamageSound.play()
	player.flash_damage()
	hud.flash_damage()
	if _round.health == 0:
		_finish(false, "机器人已停机")
		return
	# 半透明提示处于无敌期（只改根节点透明度，不与子节点贴图闪红冲突）
	player.modulate.a = 0.55
	protection.start()
	hud.notify("血量 −1    无敌 2 秒")


func _end_protection() -> void:
	player.modulate.a = 1.0
	# 持续站在陷阱上时，Area2D 不会再次发出 body_entered，需要主动用 overlaps_body 复查
	for hazard in $Hazards.get_children():
		if hazard.overlaps_body(player):
			_damage(1)
			break


func _try_exit() -> void:
	if _round.finished:
		return
	var remaining := _round.batteries_remaining()
	if remaining == 0:
		_finish(true)
	else:
		hud.notify("出口未通电，还差 %d 节电池" % remaining)


func _finish(won: bool, reason := "") -> void:
	_round.finish()
	protection.stop()
	player.modulate.a = 1.0
	# 结算时只停角色物理而不暂停整棵树，让背景动画继续动且 R 键仍可重开
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	player.move_input = 0
	game_over.emit(won, reason, _round.collected, _round.total_batteries, _round.score)


func _return_to_menu() -> void:
	var tree := get_tree()
	# 用主菜单场景整体替换当前关卡场景
	var result := tree.change_scene_to_file(MAIN_MENU)
	if result == OK:
		# 防止从暂停界面返回后，主菜单仍处于暂停状态
		tree.paused = false
	else:
		push_error("无法返回主菜单，错误码 %d" % result)
