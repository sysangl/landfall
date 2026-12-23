extends Structure
class_name Armament

signal attack

var target : Node3D

@export var turret:Node3D
@export var attack_range:Area3D
@export var attack_origin: StructureAttackOrigin
@export var rotation_speed:= 120.0

var reacquire_timer:Timer=Timer.new()

func _structure_ready() -> void:
	attack_range.body_entered.connect(_on_body_enter)
	attack_range.body_exited.connect(_on_body_exit)
	find_closest_target()
	reacquire_timer.wait_time=0.5
	reacquire_timer.one_shot = false
	reacquire_timer.timeout.connect(_reacquire)
	add_child(reacquire_timer)

func find_closest_target():
	var new_targets = attack_range.get_overlapping_bodies()
	if !new_targets.is_empty():
		new_targets.sort_custom( func(a,b): return a.global_position.distance_squared_to(global_position)<b.global_position.distance_squared_to(global_position) )
		target = new_targets[0]

func _process(delta: float) -> void:
	if target:
		turret.look_at(target.position, Vector3.UP,true)
		attack.emit()

func _reacquire():
	if !target:
		find_closest_target()

func _on_body_exit(body):
	if body == target:
		target = null
		print('lost target')
		find_closest_target()

func _on_body_enter(body):
	if !target:
		if body is Enemy:
			target = body
			print('target acquired')
		
