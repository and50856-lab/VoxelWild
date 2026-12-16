extends Node3D

func _ready() -> void:
	var world := VoxelWorld.new()
	world.name = "VoxelWorld"
	add_child(world)
	var player := VoxelPlayer.new()
	player.name = "Player"
	player.world_path = NodePath("../VoxelWorld")
	add_child(player)
	_spawn_animals()
	var hud := GameHUD.new()
	add_child(hud)
	hud.setup(player)

func _spawn_animals() -> void:
	var kinds = ["cow","pig","sheep","cow","sheep","pig"]
	var points = [Vector3(2,1,0),Vector3(-4,1,2),Vector3(5,1,-5),Vector3(-6,1,-2),Vector3(1,1,7),Vector3(7,1,3)]
	for i in range(kinds.size()):
		var animal := PeacefulAnimal.new()
		animal.animal_kind = kinds[i]
		animal.position = points[i]
		animal.name = kinds[i].capitalize() + str(i)
		add_child(animal)
