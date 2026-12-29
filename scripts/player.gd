extends CharacterBody3D

@export var walk_speed := 4.2
@export var run_speed := 7.0
@export var turn_speed := 8.0
var gravity := 18.0
var camera_pivot: Node3D
var body_mesh: MeshInstance3D
var walk_time := 0.0

func _ready() -> void:
	_build_character()
	_build_camera()

func _build_character() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)

	body_mesh = MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.36
	mesh.height = 1.72
	body_mesh.mesh = mesh
	body_mesh.position.y = 0.9
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.16, 0.22)
	mat.roughness = 0.82
	body_mesh.material_override = mat
	add_child(body_mesh)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.22
	head_mesh.height = 0.44
	head.mesh = head_mesh
	head.position.y = 1.92
	var head_mat := StandardMaterial3D.new()
	head_mat.albedo_color = Color(0.72, 0.53, 0.39)
	head.material_override = head_mat
	add_child(head)

	var hat := MeshInstance3D.new()
	var hat_mesh := CylinderMesh.new()
	hat_mesh.top_radius = 0.42
	hat_mesh.bottom_radius = 0.48
	hat_mesh.height = 0.10
	hat.mesh = hat_mesh
	hat.position.y = 2.18
	var hat_mat := StandardMaterial3D.new()
	hat_mat.albedo_color = Color(0.055, 0.045, 0.04)
	hat.material_override = hat_mat
	add_child(hat)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.55, 0)
	add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 2.2, 6.5)
	camera.rotation.x = deg_to_rad(-12)
	camera.current = true
	camera.fov = 70
	camera_pivot.add_child(camera)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	var input_dir := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var moving := direction.length() > 0.1
	var speed := run_speed if Input.is_action_pressed("run") else walk_speed
	if moving:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		var target_angle := atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, turn_speed * delta)
		walk_time += delta * speed
	else:
		velocity.x = move_toward(velocity.x, 0, walk_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0, walk_speed * 5.0 * delta)
	walk_time = fmod(walk_time, TAU)
	if body_mesh:
		body_mesh.position.y = 0.9 + (sin(walk_time * 2.0) * 0.035 if moving else 0.0)
	move_and_slide()
