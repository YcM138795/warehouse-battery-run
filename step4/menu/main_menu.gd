extends Control

const LEVEL := "res://warehouse_stage4.tscn"

# %Start 使用“场景唯一名称”查找节点，不受容器嵌套层级变化影响
@onready var start_button: Button = %Start


# 引擎内置回调：主菜单就绪后绑定按钮并自动聚焦
func _ready() -> void:
	start_button.pressed.connect(_open_level)
	# 让“开始游戏”默认获得键盘焦点，按 Enter 或空格可直接触发
	start_button.grab_focus()


func _open_level() -> void:
	# 卸载主菜单并切换到关卡场景，返回 OK 表示切换成功
	var result := get_tree().change_scene_to_file(LEVEL)
	if result != OK:
		push_error("无法打开仓库关卡，错误码 %d" % result)
