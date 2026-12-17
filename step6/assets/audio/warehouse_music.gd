extends AudioStreamPlayer


# 挂在 Autoload（自动加载）上，切场景和暂停时都会持续循环播放背景音乐
func _ready() -> void:
	# 复制一份 WAV 资源再开启循环，避免直接改动磁盘上的原始音频资源
	var loop := stream.duplicate() as AudioStreamWAV
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	# loop_end 单位是采样点数 = 音频秒数 × 采样率
	loop.loop_end = roundi(loop.get_length() * loop.mix_rate)
	stream = loop
	play()
