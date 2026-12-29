extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
var rng := RandomNumberGenerator.new()\nvar status_label: Label

func _ready() -> void:
	rng.randomize()
	_setup_environment()
	_build_ground()
	_build_village()
	_build_wind_grass()
	_build_shrine()
	_build_atmosphere()
	_spawn_player()
	_add_mobile_hint()

func _setup_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.12, 0.16, 0.29)
	sky_mat.sky_horizon_color = Color(0.78, 0.34, 0.24)
	sky_mat.ground_bottom_color = Color(0.035, 0.04, 0.06)
	sky_mat.ground_horizon_color = Color(0.24, 0.13, 0.14)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.9
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.025
	env.volumetric_fog_albedo = Color(0.55, 0.48, 0.52)
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	world.environment = env
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-28, -32, 0)
	sun.light_color = Color(1.0, 0.63, 0.43)
	sun.light_energy = 0.75
	sun.shadow_enabled = true
	add_child(sun)

func _material(color: Color, roughness := 0.82, metallic := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi

func _build_ground() -> void:
	var ground := StaticBody3D.new()
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(180, 180)
	mesh.mesh = plane
	var wet := _material(Color(0.12, 0.14, 0.17), 0.24)
	mesh.material_override = wet
	ground.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(180, 0.2, 180)
	collision.shape = shape
	collision.position.y = -0.1
	ground.add_child(collision)
	add_child(ground)

	var path_mat := _material(Color(0.28, 0.23, 0.20), 0.42)
	_box(self, Vector3(5.5, 0.035, 90), Vector3(0, 0.025, 0), path_mat)

func _build_village() -> void:
	for side in [-1, 1]:
		for i in range(5):
			var z := -24.0 + float(i) * 12.0
			_build_house(Vector3(float(side) * (9.0 + rng.randf_range(-1.0, 1.0)), 0, z), i)
	for i in range(34):
		var x := rng.randf_range(-42, 42)
		var z := rng.randf_range(-42, 42)
		if abs(x) > 13 or abs(z) > 32:
			_build_tree(Vector3(x, 0, z))
	for z in range(-30, 36, 10):
		_add_lantern(Vector3(-4.2, 0, float(z)))
		_add_lantern(Vector3(4.2, 0, float(z)))

func _build_house(pos: Vector3, index: int) -> void:
	var house := Node3D.new()
	house.position = pos
	add_child(house)
	var wood := _material(Color(0.22, 0.12, 0.085))
	var plaster := _material(Color(0.62, 0.52, 0.39))
	var roof := _material(Color(0.10, 0.12, 0.15), 0.7)
	_box(house, Vector3(7, 3.1, 6), Vector3(0, 1.55, 0), plaster)
	_box(house, Vector3(7.3, 0.22, 6.3), Vector3(0, 0.18, -0.08), wood)
	var roof_mesh := MeshInstance3D.new()
	var roof_shape := PrismMesh.new()
	roof_shape.size = Vector3(8.4, 2.0, 7.4)
	roof_mesh.mesh = roof_shape
	roof_mesh.position = Vector3(0, 3.8, 0)
	roof_mesh.material_override = roof
	house.add_child(roof_mesh)
	for x in [-2.9, 2.9]:
		_box(house, Vector3(0.18, 3.3, 0.18), Vector3(x, 1.65, 3.05), wood)
	var door_mat := _material(Color(0.12, 0.075, 0.05))
	_box(house, Vector3(1.2, 2.2, 0.12), Vector3(0, 1.1, 3.08), door_mat)
	if index % 2 == 0:
		_add_lantern(pos + Vector3(0, 2.1, 3.7))

func _build_tree(pos: Vector3) -> void:
	var tree := Node3D.new()
	tree.position = pos
	add_child(tree)
	var trunk := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.16
	cylinder.bottom_radius = 0.28
	cylinder.height = 3.2
	trunk.mesh = cylinder
	trunk.position.y = 1.6
	trunk.material_override = _material(Color(0.19, 0.105, 0.065))
	tree.add_child(trunk)
	for j in range(3):
		var crown := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 1.55 - j * 0.18
		sphere.height = 1.7
		crown.mesh = sphere
		crown.position = Vector3(0, 3.0 + j * 0.65, 0)
		crown.material_override = _material(Color(0.12 + rng.randf() * 0.08, 0.19, 0.13))
		tree.add_child(crown)

func _add_lantern(pos: Vector3) -> void:
	var post := MeshInstance3D.new()
	var pole := CylinderMesh.new()
	pole.top_radius = 0.07
	pole.bottom_radius = 0.1
	pole.height = 2.1
	post.mesh = pole
	post.position = pos + Vector3(0, 1.05, 0)
	post.material_override = _material(Color(0.16, 0.09, 0.055))
	add_child(post)
	var glow := MeshInstance3D.new()
	var cube := BoxMesh.new()
	cube.size = Vector3(0.48, 0.62, 0.48)
	glow.mesh = cube
	glow.position = pos + Vector3(0, 2.25, 0)
	var glass := _material(Color(1.0, 0.48, 0.16), 0.35)
	glass.emission_enabled = true
	glass.emission = Color(1.0, 0.27, 0.07)
	glass.emission_energy_multiplier = 2.2
	glow.material_override = glass
	add_child(glow)
	var light := OmniLight3D.new()
	light.position = pos + Vector3(0, 2.25, 0)
	light.light_color = Color(1.0, 0.42, 0.18)
	light.light_energy = 1.4
	light.omni_range = 7.5
	add_child(light)


func _build_wind_grass() -> void:
	var blade := QuadMesh.new()
	blade.size = Vector2(0.22, 0.78)
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec4 grass_color : source_color = vec4(0.16, 0.27, 0.13, 1.0);
void vertex() {
	float sway = sin(TIME * 1.8 + float(INSTANCE_ID) * 0.31 + VERTEX.y * 2.0) * 0.13;
	VERTEX.x += sway * max(VERTEX.y, 0.0);
}
void fragment() {
	ALBEDO = grass_color.rgb;
	ROUGHNESS = 0.92;
}
"""
	var grass_mat := ShaderMaterial.new()
	grass_mat.shader = shader
	blade.material = grass_mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = blade
	mm.instance_count = 220
	for i in range(mm.instance_count):
		var x := rng.randf_range(-38.0, 38.0)
		var z := rng.randf_range(-42.0, 42.0)
		if abs(x) < 4.8 or (abs(x) < 13.0 and abs(z) < 31.0):
			x += 18.0 if x >= 0.0 else -18.0
		var angle := rng.randf_range(0.0, TAU)
		var scale := rng.randf_range(0.65, 1.35)
		var basis := Basis().rotated(Vector3.UP, angle).scaled(Vector3(scale, scale, scale))
		mm.set_instance_transform(i, Transform3D(basis, Vector3(x, 0.02, z)))
	var grass := MultiMeshInstance3D.new()
	grass.multimesh = mm
	add_child(grass)

func _build_shrine() -> void:
	var red := _material(Color(0.42, 0.075, 0.055), 0.62)
	var dark := _material(Color(0.12, 0.075, 0.055), 0.55)
	_box(self, Vector3(0.48, 5.2, 0.48), Vector3(-3.0, 2.6, -39.0), red)
	_box(self, Vector3(0.48, 5.2, 0.48), Vector3(3.0, 2.6, -39.0), red)
	_box(self, Vector3(8.2, 0.48, 0.72), Vector3(0, 5.1, -39.0), dark)
	_box(self, Vector3(9.0, 0.32, 0.9), Vector3(0, 5.48, -39.0), red)
	_box(self, Vector3(4.2, 0.28, 3.0), Vector3(0, 0.18, -43.0), dark)
	var glow := OmniLight3D.new()
	glow.position = Vector3(0, 2.2, -43.0)
	glow.light_color = Color(1.0, 0.42, 0.18)
	glow.light_energy = 1.8
	glow.omni_range = 12.0
	add_child(glow)
	var shrine_zone := Area3D.new()
	shrine_zone.position = Vector3(0, 1.5, -43.0)
	var zone_shape := CollisionShape3D.new()
	var zone_box := BoxShape3D.new()
	zone_box.size = Vector3(5.0, 3.0, 5.0)
	zone_shape.shape = zone_box
	shrine_zone.add_child(zone_shape)
	shrine_zone.body_entered.connect(_on_shrine_entered)
	add_child(shrine_zone)

func _on_shrine_entered(body: Node3D) -> void:
	if body.name == "SamuraiPlayer" and status_label:
		status_label.text = "SHRINE DISCOVERED  •  JOURNEY COMPLETE"
		status_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.32))

func _build_atmosphere() -> void:
	var rain := GPUParticles3D.new()
	rain.amount = 900
	rain.lifetime = 2.4
	rain.visibility_aabb = AABB(Vector3(-35, -5, -35), Vector3(70, 35, 70))
	var rain_mesh := BoxMesh.new()
	rain_mesh.size = Vector3(0.018, 0.32, 0.018)
	var rain_mat := _material(Color(0.58, 0.68, 0.82, 0.48), 0.25)
	rain_mesh.material = rain_mat
	rain.draw_pass_1 = rain_mesh
	var rain_process := ParticleProcessMaterial.new()
	rain_process.direction = Vector3(0.08, -1.0, 0.02)
	rain_process.initial_velocity_min = 13.0
	rain_process.initial_velocity_max = 19.0
	rain_process.gravity = Vector3(0, -2.0, 0)
	rain_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rain_process.emission_box_extents = Vector3(32, 16, 32)
	rain.process_material = rain_process
	rain.position.y = 12
	rain.emitting = true
	add_child(rain)

	var leaves := GPUParticles3D.new()
	leaves.amount = 65
	leaves.lifetime = 8.0
	leaves.visibility_aabb = AABB(Vector3(-40, -4, -40), Vector3(80, 24, 80))
	var leaf_mesh := QuadMesh.new()
	leaf_mesh.size = Vector2(0.12, 0.19)
	var leaf_mat := _material(Color(0.72, 0.25, 0.10))
	leaf_mesh.material = leaf_mat
	leaves.draw_pass_1 = leaf_mesh
	var leaf_process := ParticleProcessMaterial.new()
	leaf_process.direction = Vector3(0.7, -0.4, 0.1)
	leaf_process.initial_velocity_min = 0.35
	leaf_process.initial_velocity_max = 1.2
	leaf_process.gravity = Vector3(0, -0.08, 0)
	leaf_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	leaf_process.emission_box_extents = Vector3(30, 10, 30)
	leaves.process_material = leaf_process
	leaves.position.y = 7
	leaves.emitting = true
	add_child(leaves)

func _spawn_player() -> void:
	var player := PLAYER_SCRIPT.new()
	player.name = "SamuraiPlayer"
	player.position = Vector3(0, 0.2, 8)
	add_child(player)

func _add_mobile_hint() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var label := Label.new()
	label.text = "SHINRA  •  OBJECTIVE: REACH THE TORII SHRINE  •  MOVE / RUN / DRAG TO LOOK"
	status_label = label
	label.position = Vector2(22, 20)
	label.add_theme_font_size_override("font_size", 18)
	label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.62))
	layer.add_child(label)
