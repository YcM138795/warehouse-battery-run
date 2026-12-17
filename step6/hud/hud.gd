extends CanvasLayer

signal restart_requested
signal menu_requested

var _round_finished := false
var _damage_tween: Tween

@onready var dialog = $RoundDialog


func _ready() -> void:
	dialog.continued.connect(_resume)
	# 将子弹窗的按钮信号向上转发给关卡脚本，避免关卡直接依赖弹窗内部
	dialog.restarted.connect(restart_requested.emit)
	dialog.menu_requested.connect(menu_requested.emit)
	%Pause.pressed.connect(_pause)
	$MessageTimer.timeout.connect(%Message.hide)


# 引擎内置回调：监听未被 UI 消费的按键；因 HUD 设为 Always，暂停时仍会响应 Esc
func _unhandled_input(event: InputEvent) -> void:
	# ui_cancel 是 Godot 内置动作（默认 Esc）；结算后禁止再打开暂停弹窗
	if _round_finished or not event.is_action_pressed(&"ui_cancel"):
		return
	if get_tree().paused:
		_resume()
	else:
		_pause()
	get_viewport().set_input_as_handled()


func begin_round() -> void:
	_round_finished = false
	%Pause.show()
	_resume()
	_hide_message()
	# 若重开时上一次红屏补间还没播完，先终止它并把红膜清回透明
	if _damage_tween and _damage_tween.is_valid():
		_damage_tween.kill()
	$DamageTint.modulate.a = 0.0


func show_health(value: int, maximum: int) -> void:
	%Health.text = "血量  %d / %d" % [value, maximum]
	# 只剩 1 滴血或归零时染成警示红，否则显示默认颜色
	%Health.modulate = Color(1.0, 0.58, 0.49) if value <= 1 else Color.WHITE


func show_batteries(count: int, total: int) -> void:
	%Batteries.text = _batteries_text(count, total)
	%ExitReady.visible = count == total


func show_score(value: int) -> void:
	%Score.text = _score_text(value)


func notify(message: String) -> void:
	%Message.text = message
	%Message.show()
	$MessageTimer.start()


func flash_damage() -> void:
	# 连续受伤时先掐掉未播完的旧补间，防止动画打架
	if _damage_tween and _damage_tween.is_valid():
		_damage_tween.kill()
	# 先让全屏红膜瞬间显现，再用补间动画在 0.34 秒内淡回透明
	$DamageTint.modulate.a = 1.0
	# 因 HUD 暂停时仍运行，这里显式设为 TWEEN_PAUSE_STOP，让红屏随游戏一同冻结
	_damage_tween = create_tween().set_pause_mode(Tween.TWEEN_PAUSE_STOP)
	_damage_tween.tween_property($DamageTint, "modulate:a", 0.0, 0.34)


func show_result(won: bool, reason: String, count: int, total: int, score: int) -> void:
	_round_finished = true
	%Pause.hide()
	_hide_message()
	dialog.show_result(won, reason, "%s     %s" % [_batteries_text(count, total), _score_text(score)])


func _hide_message() -> void:
	%Message.hide()
	$MessageTimer.stop()


func _batteries_text(count: int, total: int) -> String:
	return "电池  %d / %d" % [count, total]


func _score_text(value: int) -> String:
	return "分数  %03d" % value


func _pause() -> void:
	dialog.show_pause()
	# 冻结整棵场景树中所有可暂停节点（关卡、角色、计时器等）
	get_tree().paused = true


func _resume() -> void:
	dialog.hide()
	get_tree().paused = false
