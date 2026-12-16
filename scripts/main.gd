extends Node3D

func _ready() -> void:
	var world := VoxelWorld.new()
	world.name = "VoxelWorld"
	add_child(world)
	var player := VoxelPlayer.new()
	player.name = "Player"
	player.world_path = NodePath("../VoxelWorld")
	add_child(player)
	_spawn_animals(world)
	var hud := GameHUD.new()
	add_child(hud)
	hud.setup(player)

func _spawn_animals(world: VoxelWorld) -> void:
	var kinds := ["cow", "pig", "sheep", "cow", "sheep", "pig"]
	var points := [Vector3(2, 0, 0), Vector3(-4, 0, 2), Vector3(5, 0, -5), Vector3(-6, 0, -2), Vector3(1, 0, 7), Vector3(7, 0, 3)]
	for i in range(kinds.size()):
		var animal := PeacefulAnimal.new()
		animal.animal_kind = kinds[i]
		var point: Vector3 = points[i]
		point.y = world.get_surface_height(roundi(point.x), roundi(point.z))
		animal.position = point
		animal.name = kinds[i].capitalize() + str(i)
		add_child(animal)
