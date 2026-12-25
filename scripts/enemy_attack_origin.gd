extends Marker3D
class_name EnemyAttackOrigin

@export var bullet: PackedScene

@export_range(1,20,1) var burst:int = 1
@export_range(0.0, 1.0,0.01) var burst_wait: float = 0.1

@export var cooldown: float = 1.5
@export var audio_stream: AudioStream

@export var enemy_origin: CharacterBody3D
@export var attack_component: AttackComponent

@export_flags_3d_physics var collision_mask = 0



var cooldown_timer := Timer.new()

func _ready():
	get_parent().connect('attack', _attack)
	cooldown_timer.wait_time = cooldown
	cooldown_timer.autostart = false
	cooldown_timer.one_shot = true
	add_child(cooldown_timer)
	if attack_component:
		attack_component.attack.connect(_attack)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var coords = Global.get_selected_world_coords()
	if coords:
		coords.y = self.global_position.y
		look_at(coords, Vector3.UP, true)

func _attack():
	if cooldown_timer.time_left == 0.0:
		for i in range(burst):
			if audio_stream:
				AudioManager.play_sfx(audio_stream)
			var b:Area3D = bullet.instantiate()
			b.origin = enemy_origin
			b.collision_mask = collision_mask
			#b.set_collision_mask_value(10, true)
			Global.world_root.add_child(b)
			b.transform = global_transform
			cooldown_timer.start()
			await get_tree().create_timer(burst_wait).timeout
