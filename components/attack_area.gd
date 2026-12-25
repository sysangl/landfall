extends Area3D
class_name AttackComponent

signal attack
signal update_target(target:Node3D)

var target

func _ready() -> void:
	body_entered.connect(_on_body_enter)
	body_exited.connect(_on_body_exit)
	_get_closest_target()

func _get_closest_target():
	var candidate_targets = get_overlapping_bodies()
	if !candidate_targets.is_empty():
		candidate_targets.sort_custom( func(a,b): return a.global_position.distance_squared_to(global_position)<b.global_position.distance_squared_to(global_position) )
		target = candidate_targets[0]
	else:
		target = null
	update_target.emit(target)

func _process(_delta: float) -> void:
	if target:
		attack.emit()

func _on_body_enter(body:Node3D):
	if body is Player:
		target = body
	elif !target:
		if (body is Structure and body.is_in_group("player_structures")):
			target = body
	update_target.emit(target)

func _on_body_exit(body):
	if body == target:
		target = null
		_get_closest_target()
	update_target.emit(target)
