extends CharacterBody3D

@export var walk_speed := 4.2
@export var run_speed := 7.0
@export var turn_speed := 9.0
@export var look_sensitivity := 0.008
var gravity := 18.0
var camera_pivot: Node3D
var body_root: Node3D
var sword_root: Node3D
var walk_time := 0.0
var look_drag := false
var attack_ready := true

func _ready() -> void:
	_build_character()
	_build_camera()
	_build_mobile_hud()

func _mat(color: Color, roughness := 0.8, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _part(parent: Node3D, mesh: PrimitiveMesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.position = pos
	n.material_override = mat
	parent.add_child(n)
	return n

func _build_character() -> void:
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collider.shape = capsule
	collider.position.y = 0.9
	add_child(collider)

	body_root = Node3D.new()
	body_root.position.y = 0.0
	add_child(body_root)
	var cloth := _mat(Color(0.10, 0.14, 0.20))
	var dark := _mat(Color(0.035, 0.045, 0.06))
	var skin := _mat(Color(0.68, 0.48, 0.35))
	var armor := _mat(Color(0.22, 0.10, 0.075), 0.48, 0.25)
	var gold := _mat(Color(0.72, 0.42, 0.13), 0.35, 0.65)
	var torso := CapsuleMesh.new()
	torso.radius = 0.39
	torso.height = 1.05
	_part(body_root, torso, Vector3(0, 1.25, 0), cloth)
	var chest := BoxMesh.new()
	chest.size = Vector3(0.78, 0.52, 0.16)
	_part(body_root, chest, Vector3(0, 1.35, -0.27), armor)
	var belt := BoxMesh.new()
	belt.size = Vector3(0.78, 0.12, 0.48)
	_part(body_root, belt, Vector3(0, 0.91, 0), gold)

	var head := SphereMesh.new()
	head.radius = 0.23
	head.height = 0.46
	_part(body_root, head, Vector3(0, 1.98, 0), skin)
	var hair := SphereMesh.new()
	hair.radius = 0.245
	hair.height = 0.30
	_part(body_root, hair, Vector3(0, 2.12, 0), dark)
	var hat := CylinderMesh.new()
	hat.top_radius = 0.43
	hat.bottom_radius = 0.50
	hat.height = 0.10
	_part(body_root, hat, Vector3(0, 2.22, 0), dark)

	for side in [-1.0, 1.0]:
		var leg := CapsuleMesh.new()
		leg.radius = 0.17
		leg.height = 0.78
		_part(body_root, leg, Vector3(side * 0.20, 0.42, 0), dark)
		var arm := CapsuleMesh.new()
		arm.radius = 0.14
		arm.height = 0.72
		var arm_node := _part(body_root, arm, Vector3(side * 0.48, 1.27, 0), cloth)
		arm_node.rotation.z = side * deg_to_rad(-18.0)
		var shoulder := SphereMesh.new()
		shoulder.radius = 0.22
		shoulder.height = 0.32
		_part(body_root, shoulder, Vector3(side * 0.43, 1.55, 0), armor)

	sword_root = Node3D.new()
	sword_root.position = Vector3(0.43, 1.0, -0.10)
	sword_root.rotation.z = deg_to_rad(-18.0)
	body_root.add_child(sword_root)
	var grip := CylinderMesh.new()
	grip.top_radius = 0.045
	grip.bottom_radius = 0.045
	grip.height = 0.42
	_part(sword_root, grip, Vector3(0, 0.18, 0), dark)
	var blade := BoxMesh.new()
	blade.size = Vector3(0.055, 1.0, 0.09)
	_part(sword_root, blade, Vector3(0, 0.88, 0), _mat(Color(0.72, 0.79, 0.85), 0.2, 0.85))
	var guard := BoxMesh.new()
	guard.size = Vector3(0.28, 0.055, 0.12)
	_part(sword_root, guard, Vector3(0, 0.42, 0), gold)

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

func _build_mobile_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "MobileHUD"
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(root)
	var size := get_viewport().get_visible_rect().size
	_add_touch_button(root, "▲", "move_forward", Vector2(92, size.y - 174), Vector2(62, 58))
	_add_touch_button(root, "▼", "move_back", Vector2(92, size.y - 52), Vector2(62, 48))
	_add_touch_button(root, "◀", "move_left", Vector2(26, size.y - 112), Vector2(62, 58))
	_add_touch_button(root, "▶", "move_right", Vector2(158, size.y - 112), Vector2(62, 58))
	_add_touch_button(root, "RUN", "run", Vector2(size.x - 190, size.y - 104), Vector2(76, 66))
	var attack := Button.new()
	attack.text = "STRIKE"
	attack.position = Vector2(size.x - 105, size.y - 174)
	attack.size = Vector2(88, 62)
	attack.focus_mode = Control.FOCUS_NONE
	attack.add_theme_font_size_override("font_size", 16)
	attack.pressed.connect(_swing_sword)
	root.add_child(attack)
	var hint := Label.new()
	hint.text = "DRAG RIGHT SIDE TO LOOK"
	hint.position = Vector2(size.x * 0.5 - 105, size.y - 38)
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(1.0, 0.82, 0.62))
	root.add_child(hint)

func _add_touch_button(parent: Control, caption: String, action: String, pos: Vector2, button_size: Vector2) -> void:
	var b := Button.new()
	b.text = caption
	b.position = pos
	b.size = button_size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 20)
	b.button_down.connect(_set_action.bind(action, true))
	b.button_up.connect(_set_action.bind(action, false))
	parent.add_child(b)

func _set_action(action: String, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)

func _swing_sword() -> void:
	if not attack_ready:
		return
	attack_ready = false
	var tween := create_tween()
	tween.tween_property(sword_root, "rotation:z", deg_to_rad(105.0), 0.12)
	tween.tween_property(sword_root, "rotation:z", deg_to_rad(-18.0), 0.22)
	tween.tween_callback(func(): attack_ready = true)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		if event.position.x > get_viewport().get_visible_rect().size.x * 0.38:
			rotation.y -= event.relative.x * look_sensitivity
			camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - event.relative.y * look_sensitivity, deg_to_rad(-55), deg_to_rad(25))
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		rotation.y -= event.relative.x * look_sensitivity
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x - event.relative.y * look_sensitivity, deg_to_rad(-55), deg_to_rad(25))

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
	if body_root:
		body_root.position.y = sin(walk_time * 2.0) * 0.035 if moving else 0.0
	move_and_slide()
