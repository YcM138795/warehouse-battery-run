extends CanvasLayer

const SAMPLE_INTERVAL_MS: int = 500
const RENDER_FPS_LIMIT: int = 30

@export var player: WarehousePlayer

var _original_max_fps: int
var _last_sample_ms: int
var _last_physics_frames: int
var _render_updates: int = 0
var _limit_enabled: bool = false

@onready var _robot_readout: Label = $Readout/Metrics/Robot
@onready var _frame_readout: Label = $Readout/Metrics/Frames


# 引擎内置回调：就绪时记录原始帧率上限和采样起点
func _ready() -> void:
	_original_max_fps = Engine.max_fps
	_last_sample_ms = Time.get_ticks_msec() # 记录系统当前时间戳（毫秒）
	_last_physics_frames = Engine.get_physics_frames()


# 引擎内置回调：每个渲染帧自动执行一次，实时刷新调试面板文字
func _process(delta: float) -> void:
	_render_updates += 1
	var contact: String = "接地" if player.is_on_floor() else "空中"
	if player.is_on_wall():
		contact += " · 碰墙"
	if player.intro_playing:
		contact += " · 入场跳跃 %d/%d" % [player.intro_jumps_started, player.intro_jumps_total]
	_robot_readout.text = "方向 %+.0f   速度 (%d, %d) px/s   %s   掉落 %d 次" % [
		player.move_input, roundi(player.velocity.x), roundi(player.velocity.y),
		contact, player.fall_count,
	]

	var now_ms: int = Time.get_ticks_msec()
	var elapsed_ms: int = now_ms - _last_sample_ms
	if elapsed_ms >= SAMPLE_INTERVAL_MS:
		var physics_frames: int = Engine.get_physics_frames()
		# 在同一段真实时间内统计画面更新和物理步。
		var render_rate: float = _render_updates * 1000.0 / elapsed_ms #Engine.get_process_frames()
		var physics_rate: float = (physics_frames - _last_physics_frames) * 1000.0 / elapsed_ms
		var limit_text: String = " · 已限帧" if _limit_enabled else ""
		_frame_readout.text = (
			"渲染 %.0f FPS · delta %.1f ms%s\n物理 %.0f 步/秒 · 目标 %d Hz · delta %.1f ms"
			% [render_rate, delta * 1000.0, limit_text,
				physics_rate, Engine.physics_ticks_per_second, player.physics_delta * 1000.0]
		)
		_render_updates = 0
		_last_sample_ms = now_ms
		_last_physics_frames = physics_frames


# 引擎内置回调：监听 F 键在 30 FPS 与原上限之间切换；暂停时随关卡冻结
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_frame_limit"):
		_limit_enabled = not _limit_enabled
		Engine.max_fps = RENDER_FPS_LIMIT if _limit_enabled else _original_max_fps
		get_viewport().set_input_as_handled() # 标记该按键已处理，防止向下穿透触发其他逻辑


# 引擎内置回调：节点离开场景树（如返回主菜单）时恢复原本的帧率上限
func _exit_tree() -> void:
	if _limit_enabled:
		Engine.max_fps = _original_max_fps
