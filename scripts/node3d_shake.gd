extends Node3D
class_name Node3DShake

var base_position:=Vector3.ZERO

@onready var noise := FastNoiseLite.new()
var noise_y = 0

@export_category('Shake')
## How quickly shaking disappears
@export var decay:float = 2.0
## Maximum offset
@export var max_offset:Vector3=Vector3(0.1,0.1,0.1)
## Maximum rotation in radians
@export var max_rotation:Vector3=Vector3(0.1,0.1,0.1)
var trauma: float = 0.0
var trauma_power = 2.0


func _ready() -> void:
	randomize()
	noise.seed = randi()

func _process(delta: float) -> void:
	if trauma:
		if base_position == Vector3.ZERO and position != Vector3.ZERO: base_position = position
		trauma = max(trauma - decay * delta, 0)
		_shake()
		if trauma == 0:
			position = base_position
			rotation = Vector3.ZERO


func add_trauma(amount:float=1.0)->void:
	print('Adding trauma ', amount)
	trauma = min(trauma + amount, 1.0)

func _shake()->void:
	var amount = pow(trauma, trauma_power)
	noise_y += 4
	rotation = max_rotation * amount * noise.get_noise_2d(0.0, noise_y)
	position = base_position + max_offset * amount * (Vector3(noise.get_noise_2d(100.0, noise_y),noise.get_noise_2d(200.0, noise_y),noise.get_noise_2d(300.0, noise_y)))
