extends Node2D


# 播放电池拾取特效：喷发一次粒子 + 分数向上飘出并淡出，播完自动销毁自身
func play(points: int) -> void:
	var score: Label = $Score
	score.text = "+%d" % points
	# 触发一次性粒子喷发（Particles 节点已设 one_shot = true）
	$Particles.emitting = true
	# set_parallel() 让后面两条补间同时执行（默认是排队依次执行）
	var rise := create_tween().set_parallel()
	rise.tween_property(score, "position:y", score.position.y - 28.0, 0.62)
	# 延迟 0.20 秒后再开始淡出，让玩家先看清数字
	rise.tween_property(score, "modulate:a", 0.0, 0.42).set_delay(0.20)
	# 动画全部播完后调用 queue_free 销毁整个特效节点，避免内存残留
	rise.finished.connect(queue_free)
