extends Director
## Assigns and keeps track of Objectives. [br]
class_name ObjectivesDirector

signal objective_completed
signal objective_stage_completed
signal objective_updated(title:String, description:String)

var current_objective = {
	'title': 'Unknown Objective',
	'description' : 'DATA_FILE_CORRUPTED'
}

enum ObjectiveTypes {
	REACH,
	SURVIVE,
	BUILD,
	DESTROY
}

func _ready() -> void:
	priority = 0
	Global.objectives_director = self
	
func run():
	_generate_objective(ObjectiveTypes.REACH)


func _generate_objective(type:ObjectiveTypes):
	match type:
		ObjectiveTypes.REACH:
			var target_location = Vector3(randi_range(300,500),0, randi_range(300,500))
			var ta := Area3D.new()
			var ta_c := CollisionShape3D.new()
			var ta_c_s := BoxShape3D.new()
			ta_c_s.size = Vector3(10,10,10)
			ta_c.shape = ta_c_s
			ta.add_child(ta_c)
			Global.world_root.add_child(ta)
			objective_updated.emit('Investigate ' + str(target_location), '')
			ta.connect('body_enter', func (body): if body == Global.player_node: objective_updated.emit('Survive', '???'))
