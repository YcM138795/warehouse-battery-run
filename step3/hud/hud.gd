extends CanvasLayer

signal start_requested


func _ready() -> void:
	$Menu/Start.pressed.connect(start_requested.emit)
	$MessageTimer.timeout.connect($Message.hide)


func begin_round() -> void:
	$Menu.hide()
	$Message.hide()
	$MessageTimer.stop()


func show_health(value: int) -> void:
	$Status/Health.text = "血量  %d" % value


func show_batteries(count: int, total: int) -> void:
	$Status/Batteries.text = "电池  %d / %d" % [count, total]


func show_score(value: int) -> void:
	$Status/Score.text = "分数  %03d" % value


func notify(message: String) -> void:
	$Message.text = message
	$Message.show()
	$MessageTimer.start()


func show_result(won: bool) -> void:
	$Message.hide()
	$Menu/Title.text = "仓库已通电" if won else "机器人已停机"
	$Menu/Hint.text = "%s     %s" % [$Status/Batteries.text, $Status/Score.text]
	$Menu/Start.text = "重新开始    R"
	$Menu.show()
