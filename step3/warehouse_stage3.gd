extends Node2D

signal score_changed(score: int)
signal health_changed(health: int)
signal batteries_changed(count: int, total: int)
signal game_over(won: bool)

enum State { READY, PLAYING, FINISHED }

const MAX_HEALTH := 3

var state := State.READY
var score := 0
var health := MAX_HEALTH
var collected := 0

@onready var player: WarehousePlayer = $Player
@onready var hud = $HUD
@onready var batteries := $Batteries.get_children()
@onready var gate = $Exit
@onready var protection: Timer = $Protection


func _ready() -> void:
	player.set_physics_process(false)
	for battery in batteries:
		battery.collected.connect(_collect)
	for hazard in $Hazards.get_children():
		hazard.damage_requested.connect(_damage)
	player.fell.connect(_finish.bind(false))
	gate.reached.connect(_try_exit)
	health_changed.connect(hud.show_health)
	score_changed.connect(hud.show_score)
	batteries_changed.connect(hud.show_batteries)
	batteries_changed.connect(gate.update_power)
	game_over.connect(hud.show_result)
	hud.start_requested.connect(_start_round)
	protection.timeout.connect(_end_protection)
	_refresh_status()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"reset_position") or (
		state != State.PLAYING and event.is_action_pressed(&"ui_accept")
	):
		_start_round()
		get_viewport().set_input_as_handled()


func _start_round() -> void:
	state = State.PLAYING
	health = MAX_HEALTH
	score = 0
	collected = 0
	protection.stop()
	player.modulate.a = 1.0
	player.fall_count = 0
	player.respawn()
	player.set_physics_process(true)
	for battery in batteries:
		battery.show()
	hud.begin_round()
	_refresh_status()


func _refresh_status() -> void:
	health_changed.emit(health)
	score_changed.emit(score)
	batteries_changed.emit(collected, batteries.size())


func _collect(points: int) -> void:
	if state != State.PLAYING:
		return
	collected += 1
	score += points
	score_changed.emit(score)
	batteries_changed.emit(collected, batteries.size())
	if gate.powered:
		hud.notify("电池已集齐，前往右侧出口")
	else:
		hud.notify("电池 +1    得分 +%d" % points)


func _damage(amount: int) -> void:
	if state != State.PLAYING or not protection.is_stopped():
		return
	health = maxi(health - amount, 0)
	health_changed.emit(health)
	if health == 0:
		_finish(false)
		return
	player.modulate.a = 0.55
	protection.start()
	hud.notify("血量 −1    无敌 2 秒")


func _end_protection() -> void:
	player.modulate.a = 1.0
	# 持续站在陷阱上时，Area2D 不会再次发出 body_entered。
	for hazard in $Hazards.get_children():
		if hazard.overlaps_body(player):
			_damage(1)
			break


func _try_exit() -> void:
	if state != State.PLAYING:
		return
	if gate.powered:
		_finish(true)
	else:
		hud.notify("出口未通电，还差 %d 节电池" % (batteries.size() - collected))


func _finish(won: bool) -> void:
	state = State.FINISHED
	protection.stop()
	player.modulate.a = 1.0
	player.set_physics_process(false)
	player.velocity = Vector2.ZERO
	player.move_input = 0
	game_over.emit(won)
