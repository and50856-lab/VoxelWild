extends Node3D
class_name VoxelWorld

const GRASS = 0
const DIRT = 1
const WOOD = 2
const LEAVES = 3
const STONE = 4
const PLANKS = 5
const GLASS = 6
const TORCH = 7
const SIZE = 18
var blocks: Dictionary = {}
var materials: Array[StandardMaterial3D] = []
var sun: DirectionalLight3D
var time_of_day := 0.25
var day_speed := 0.012
var terrain_grass_multimesh: MultiMesh
var terrain_dirt_multimesh: MultiMesh

func _ready() -> void:
	_make_materials()
	_build_terrain()
	_build_trees()
	_build_house(Vector3(4, 0, 4))
	_build_house(Vector3(-5, 0, -3))
	_build_water()
	_build_sun()

func _make_materials() -> void:
	var colors = [Color(0.28,0.62,0.20), Color(0.38,0.23,0.12), Color(0.34,0.19,0.09), Color(0.18,0.48,0.16), Color(0.42,0.43,0.45), Color(0.57,0.36,0.19), Color(0.55,0.78,0.84,0.42), Color(1.0,0.65,0.18)]
	for c in colors:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.88
		if c.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		materials.append(m)

func _cube_mesh(size: Vector3, material: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = material
	return mi

func _static_box(pos: Vector3, size: Vector3, material: Material, block_type: int = -1, create_visual: bool = true) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	if create_visual:
		var visual := _cube_mesh(size, material)
		body.add_child(visual)
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	add_child(body)
	if block_type >= 0:
		blocks[Vector3i(roundi(pos.x), roundi(pos.y), roundi(pos.z))] = {"type": block_type, "node": body}
	return body

func _build_terrain() -> void:
	var tile_count := SIZE * SIZE
	var dirt_mesh := BoxMesh.new()
	dirt_mesh.size = Vector3(1, 2, 1)
	dirt_mesh.material = materials[DIRT]
	var dirt_multimesh := MultiMesh.new()
	dirt_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	dirt_multimesh.mesh = dirt_mesh
	terrain_dirt_multimesh = dirt_multimesh
	dirt_multimesh.instance_count = tile_count
	var dirt_visual := MultiMeshInstance3D.new()
	dirt_visual.name = "TerrainDirtVisual"
	dirt_visual.multimesh = dirt_multimesh
	add_child(dirt_visual)

	var grass_mesh := BoxMesh.new()
	grass_mesh.size = Vector3.ONE
	grass_mesh.material = materials[GRASS]
	terrain_grass_multimesh = MultiMesh.new()
	terrain_grass_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	terrain_grass_multimesh.mesh = grass_mesh
	terrain_grass_multimesh.instance_count = tile_count
	var grass_visual := MultiMeshInstance3D.new()
	grass_visual.name = "TerrainGrassVisual"
	grass_visual.multimesh = terrain_grass_multimesh
	add_child(grass_visual)

	var instance_index := 0
	for x in range(-(SIZE >> 1), SIZE >> 1):
		for z in range(-(SIZE >> 1), SIZE >> 1):
			var h := int(round(sin(float(x) * 0.35) * 0.55 + cos(float(z) * 0.29) * 0.45))
			var dirt_pos := Vector3(x, h - 1.5, z)
			var grass_pos := Vector3(x, h - 0.5, z)
			dirt_multimesh.set_instance_transform(instance_index, Transform3D(Basis.IDENTITY, dirt_pos))
			terrain_grass_multimesh.set_instance_transform(instance_index, Transform3D(Basis.IDENTITY, grass_pos))
			_static_box(dirt_pos, Vector3(1, 2, 1), materials[DIRT], DIRT, false)
			var grass_body := _static_box(grass_pos, Vector3.ONE, materials[GRASS], GRASS, false)
			blocks[Vector3i(x, roundi(dirt_pos.y), z)]["terrain_dirt_instance"] = instance_index
			blocks[Vector3i(x, roundi(grass_pos.y), z)]["terrain_instance"] = instance_index
			instance_index += 1

func get_surface_height(x: int, z: int) -> int:
	return int(round(sin(float(x) * 0.35) * 0.55 + cos(float(z) * 0.29) * 0.45))

func _build_trees() -> void:
	for p in [Vector3(-6,0,-5), Vector3(-2,0,6), Vector3(7,0,-5), Vector3(6,0,7), Vector3(-7,0,3)]:
		for y in range(1, 4):
			_static_box(p + Vector3(0,y,0), Vector3(0.55,1,0.55), materials[WOOD], WOOD)
		for dx in range(-1,2):
			for dz in range(-1,2):
				for dy in range(3,5):
					if abs(dx)+abs(dz)+abs(dy-3) < 4:
						_static_box(p + Vector3(dx,dy,dz), Vector3.ONE, materials[LEAVES], LEAVES)

func _build_house(origin: Vector3) -> void:
	for x in range(5):
		for z in range(5):
			_static_box(origin + Vector3(x,0.05,z), Vector3(1,0.15,1), materials[PLANKS], PLANKS)
	for y in range(1,4):
		for x in range(5):
			for z in range(5):
				if x == 0 or x == 4 or z == 0 or z == 4:
					if not (x == 2 and z == 0 and y < 3):
						var mat = materials[WOOD] if y == 3 else materials[PLANKS]
						_static_box(origin + Vector3(x,y,z), Vector3.ONE, mat, PLANKS)
	for x in range(5):
		for z in range(5):
			_static_box(origin + Vector3(x,4,z), Vector3.ONE, materials[WOOD])
	# Windows and a hinged door
	for p in [origin + Vector3(0,2,2), origin + Vector3(4,2,2)]:
		var window_body := _static_box(p, Vector3(0.12,1,1), materials[GLASS])
		window_body.set_meta("window", true)
		window_body.set_meta("open", false)
	var door := StaticBody3D.new()
	door.position = origin + Vector3(1.55,1,0)
	door.set_meta("door", true)
	door.set_meta("open", false)
	var panel := _cube_mesh(Vector3(0.86,1.9,0.12), materials[WOOD])
	panel.position = Vector3(0.43,0,0)
	door.add_child(panel)
	var dc := CollisionShape3D.new()
	var ds := BoxShape3D.new()
	ds.size = Vector3(0.86,1.9,0.12)
	dc.shape = ds
	dc.position = Vector3(0.43,0,0)
	door.add_child(dc)
	add_child(door)

func _build_water() -> void:
	var water := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(8,5)
	water.mesh = plane
	water.material_override = materials[GLASS]
	water.position = Vector3(-5,-0.05,0)
	add_child(water)

func _build_sun() -> void:
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45,-35,0)
	sun.light_energy = 1.0
	add_child(sun)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = ProceduralSkyMaterial.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.55,0.62,0.72)
	e.ambient_light_energy = 0.7
	env.environment = e
	add_child(env)

func _process(delta: float) -> void:
	time_of_day = fposmod(time_of_day + delta * day_speed, 1.0)
	var angle := time_of_day * TAU
	sun.rotation.x = angle - PI * 0.5
	sun.light_energy = clampf(sin(angle) * 1.25, 0.08, 1.15)

func break_block(pos: Vector3i) -> void:
	if not blocks.has(pos):
		return
	var data: Dictionary = blocks[pos]
	if is_instance_valid(data.node):
		data.node.queue_free()
	var hidden := Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), Vector3.ZERO)
	if data.has("terrain_instance") and terrain_grass_multimesh != null:
		terrain_grass_multimesh.set_instance_transform(data.terrain_instance, hidden)
	if data.has("terrain_dirt_instance") and terrain_dirt_multimesh != null:
		terrain_dirt_multimesh.set_instance_transform(data.terrain_dirt_instance, hidden)
	blocks.erase(pos)

func place_block(pos: Vector3i, block_type: int) -> void:
	if blocks.has(pos):
		return
	if block_type == TORCH:
		add_torch(Vector3(pos))
		return
	var mat: Material = materials[block_type]
	_static_box(Vector3(pos), Vector3.ONE, mat, block_type)

func add_torch(pos: Vector3) -> void:
	var body := _static_box(pos, Vector3(0.12,0.55,0.12), materials[TORCH], TORCH)
	var light := OmniLight3D.new()
	light.position = Vector3(0,0.5,0)
	light.light_color = Color(1.0,0.62,0.28)
	light.light_energy = 1.8
	light.omni_range = 7.0
	body.add_child(light)
