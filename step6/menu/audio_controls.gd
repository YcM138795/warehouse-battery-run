extends HBoxContainer


func _ready() -> void:
	# 把两个开关按钮分别绑定到 AudioServer 的 Music 和 SFX 音频总线
	_bind_button($Music, &"Music", "音乐")
	_bind_button($Sfx, &"SFX", "音效")


func _bind_button(button: Button, bus: StringName, label: String) -> void:
	# 按名称查询音频总线编号（配置见 default_bus_layout.tres）
	var index := AudioServer.get_bus_index(bus)
	# toggled 是开关按钮切换状态时自动发出的信号，自带参数 enabled: bool
	button.toggled.connect(_set_bus.bind(button, index, label))
	# 读取全局总线当前的静音状态，实现跨场景同步显示
	var enabled := not AudioServer.is_bus_mute(index)
	# 只同步按钮按下外观而不触发 toggled 信号，避免初始化时重复调用
	button.set_pressed_no_signal(enabled)
	_set_bus(enabled, button, index, label)


func _set_bus(enabled: bool, button: Button, index: int, label: String) -> void:
	# AudioServer 是全局引擎单例，设静音后会跨场景一直生效
	AudioServer.set_bus_mute(index, not enabled)
	button.text = "%s %s" % [label, "开" if enabled else "关"]
