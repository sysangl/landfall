class_name Player
extends CharacterBody3D

signal updated_view_mode(mode:VIEW_MODES)

enum VIEW_MODES {
	NORMAL,
	INTERACT,
	BUILD,
	MAP
}

@onready var _camera_pivot: Node3D = $CameraPivot
@onready var _camera: Camera3D = $CameraPivot/CameraArm/Camera3D

@onready var _model: Node3D = $Model

@export var ghost_mode: bool = false

@export var move_speed := 15.0
@export var acceleration := 15.0
@export var stopping_speed := 40.0
@export var rotation_speed := 4.0

@onready var _last_input_direction := global_basis.z

var _camera_mode = true

var _camera_input_direction:= Vector2.ZERO

var mouse_sensitivity = 0.1

func _ready() -> void:
	Global.player_node = self
	Global.player_loaded.emit()

	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	updated_view_mode.emit(VIEW_MODES.NORMAL)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact_mode"):
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			updated_view_mode.emit(VIEW_MODES.INTERACT)
		else: 
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			updated_view_mode.emit(VIEW_MODES.NORMAL)

	if Input.is_action_just_pressed("zoom_in"):
		#_camera.position.z = clampf(_camera.position.z - 0.4, 4.0, 36.0)
		$CameraPivot/CameraArm.spring_length = clampf(_camera.position.z - 0.4, 4.0, 36.0)
	elif Input.is_action_just_pressed("zoom_out"):
		#_camera.position.z = clampf(_camera.position.z + 0.4, 4.0, 36.0)
		$CameraPivot/CameraArm.spring_length = clampf(_camera.position.z + 0.4, 4.0, 36.0)

func _unhandled_input(event: InputEvent) -> void:
	var player_is_using_mouse := (
		event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	)
	if player_is_using_mouse:
		_camera_input_direction.x = -event.relative.x * mouse_sensitivity
		_camera_input_direction.y = -event.relative.y * mouse_sensitivity

func _physics_process(delta: float) -> void:

	_camera_pivot.rotation.y += _camera_input_direction.x * delta
	_camera_pivot.rotation.x += _camera_input_direction.y * delta
	_camera_pivot.rotation.x = clamp(_camera_pivot.rotation.x, PI/(-5.5), 0.1)
	
	_camera_input_direction = Vector2.ZERO
	
	var raw_input := Input.get_vector("left", "right", "forward","back")
	var forward : Vector3 = _camera.global_basis.z
	var right : Vector3 = _camera.global_basis.x
	var move_direction := forward * raw_input.y + right * raw_input.x
	move_direction.y = 0.0
	move_direction = move_direction.normalized()
	
	if move_direction.length() > 0.2:
		_last_input_direction = move_direction.normalized()
	
	var y_velocity := velocity.y
	velocity.y = 0.0
	velocity = velocity.move_toward(move_direction * move_speed, acceleration * delta)
	if is_equal_approx(move_direction.length_squared(), 0.0) and velocity.length_squared() < stopping_speed:
		velocity = Vector3.ZERO
	
	if not ghost_mode:
		velocity.y += y_velocity + get_gravity().y * delta * 4

	var target_angle = Vector3.FORWARD.signed_angle_to(_last_input_direction, Vector3.UP)
	_model.global_rotation.y = lerp_angle(_model.rotation.y, target_angle, rotation_speed * delta)

	move_and_slide()
