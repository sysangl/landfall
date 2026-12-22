extends CharacterBody3D
class_name Enemy

@export var speed:float = 3

var _nav_agent:=NavigationAgent3D.new()

func _ready() -> void:
	add_child(_nav_agent)
	actor_setup.call_deferred()

func actor_setup():
	await get_tree().physics_frame
	_nav_agent.target_position = Global.player_base_position

func _physics_process(delta: float) -> void:
	if _nav_agent.is_navigation_finished():
		return
	var current_pos: Vector3 = global_position
	var next_path_pos:Vector3 = _nav_agent.get_next_path_position()
	velocity = current_pos.direction_to(next_path_pos) * speed
	move_and_slide()
