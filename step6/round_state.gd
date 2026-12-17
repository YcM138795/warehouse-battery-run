extends RefCounted

const MAX_HEALTH := 3

var health := MAX_HEALTH
var score := 0
var collected := 0
var total_batteries := 0
var finished := false


func reset(battery_count: int) -> void:
	health = MAX_HEALTH
	score = 0
	collected = 0
	total_batteries = battery_count
	finished = false


func collect(points: int) -> void:
	collected += 1
	score += points


func take_damage(amount: int) -> void:
	health = maxi(health - amount, 0)


func batteries_remaining() -> int:
	return total_batteries - collected


func finish() -> void:
	finished = true
