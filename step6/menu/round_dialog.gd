extends Control

# 对外信号：弹窗组件只汇报按钮被点击，由上层 HUD/关卡决定具体怎么处理
signal continued
signal restarted
signal menu_requested

@onready var continue_button: Button = %Continue
@onready var restart_button: Button = %Restart


func _ready() -> void:
	# 把按钮的 pressed 信号直接转发为本组件的自定义信号
	continue_button.pressed.connect(continued.emit)
	restart_button.pressed.connect(restarted.emit)
	%MainMenu.pressed.connect(menu_requested.emit)


# 切换为“暂停模式”：隐藏成绩、显示“继续游戏”并自动聚焦
func show_pause() -> void:
	%Title.text = "游戏暂停"
	%Summary.hide()
	continue_button.show()
	show()
	continue_button.grab_focus()


# 切换为“结算模式”：显示胜负标题与成绩、隐藏“继续游戏”并聚焦“重新开始”
func show_result(won: bool, reason: String, summary: String) -> void:
	%Title.text = "仓库已通电" if won else reason
	%Summary.text = summary
	%Summary.show()
	continue_button.hide()
	show()
	restart_button.grab_focus()
