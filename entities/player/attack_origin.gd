extends Marker3D


@export var bullet: PackedScene

func _ready():
	get_parent().connect('attack', _attack)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var coords = Global.get_selected_world_coords()
	if coords:
		coords.y = self.global_position.y
		look_at(coords, Vector3.UP, true)

func _attack():
	var b = bullet.instantiate()
	Global.world_root.add_child(b)
	b.transform = global_transform
