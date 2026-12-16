extends CharacterBody3D
class_name VoxelPlayer

signal target_changed(animal: PeacefulAnimal)
signal status_changed(message: String)

@export var world_path: NodePath
var world: VoxelWorld
var camera: Camera3D
var pitch := 0.0
var yaw := 0.0
var move_input := Vector2.ZERO
var look_input := Vector2.ZERO
var selected_block := 0
var inventory := [0, 1, 2, 3, 4, 5, 6, 7]
var target_animal: PeacefulAnimal
var pet_target: PeacefulAnimal
var petting := false
var pet_time := 0.0
var hand: MeshInstance3D
var arm: MeshInstance3D
var body_pivot: Node3D

func _ready() -> void:
	world = get_node(world_path) as VoxelWorld
	position = Vector3(0, 3, 0)
	var col := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.8
	col.shape = capsule
	col.position.y = 0.9
	add_child(col)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.58, 0)
	camera.current = true
	add_child(camera)
	_make_third_hand()
	if not OS.has_feature("mobile"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _make_third_hand() -> void:
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.78, 0.57, 0.42)
	arm = MeshInstance3D.new()
	var sleeve := BoxMesh.new()
	sleeve.size = Vector3(0.19, 0.19, 0.95)
	arm.mesh = sleeve
	arm.material_override = skin
	arm.position = Vector3(0, -0.78, -0.82)
	camera.add_child(arm)
	arm.visible = false

	hand = MeshInstance3D.new()
	var palm := BoxMesh.new()
	palm.size = Vector3(0.27, 0.12, 0.30)
	hand.mesh = palm
	hand.material_override = skin
	hand.position = Vector3(0, -0.82, -1.35)
	camera.add_child(hand)
	hand.visible = false

	body_pivot = Node3D.new()
	body_pivot.position = Vector3(0, 0.85, 0.18)
	add_child(body_pivot)
	var torso := MeshInstance3D.new()
	var torso_mesh := BoxMesh.new()
	torso_mesh.size = Vector3(0.62, 0.8, 0.32)
	torso.mesh = torso_mesh
	var shirt := StandardMaterial3D.new()
	shirt.albedo_color = Color(0.24, 0.32, 0.48)
	torso.material_override = shirt
	torso.position = Vector3(0, -0.38, 0.16)
	body_pivot.add_child(torso)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_view(event.relative * 0.0025)
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventKey and event.pressed and event.keycode == KEY_E:
		interact_target()
	if event is InputEventMouseButton and event.pressed and not OS.has_feature("mobile"):
		if event.button_index == MOUSE_BUTTON_LEFT:
			break_target()
		if event.button_index == MOUSE_BUTTON_RIGHT:
			place_target()

func rotate_view(delta: Vector2) -> void:
	yaw -= delta.x
	pitch = clampf(pitch - delta.y, -1.35, 1.35)
	rotation.y = yaw
	camera.rotation.x = pitch

func set_move_input(value: Vector2) -> void:
	move_input = value.limit_length(1.0)

func set_look_input(value: Vector2) -> void:
	look_input = value.limit_length(1.0)

func _physics_process(delta: float) -> void:
	if look_input.length() > 0.05:
		rotate_view(Vector2(look_input.x, -look_input.y) * delta * 2.8)
	var input_vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if move_input.length() > 0.05:
		input_vec = move_input
	var direction := (transform.basis * Vector3(input_vec.x, 0, input_vec.y)).normalized()

	if petting:
		velocity.x = 0.0
		velocity.z = 0.0
		pet_time += delta
		body_pivot.rotation.x = sin(pet_time * 3.2) * 0.10
	else:
		velocity.x = direction.x * 4.6
		velocity.z = direction.z * 4.6
		body_pivot.rotation.x = 0.0

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	else:
		velocity.y = 0.0
		if Input.is_action_just_pressed("jump"):
			velocity.y = 6.2
	move_and_slide()
	camera.rotation.x = pitch + (sin(pet_time * 3.2) * 0.035 if petting else 0.0)
	_update_target()

func _update_target() -> void:
	var query := PhysicsRayQueryParameters3D.create(
		camera.global_position,
		camera.global_position + -camera.global_transform.basis.z * 3.0
	)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	var found: PeacefulAnimal = null
	if hit and hit.collider is PeacefulAnimal:
		found = hit.collider as PeacefulAnimal

	if target_animal != found:
		if is_instance_valid(target_animal) and target_animal != pet_target:
			target_animal.set_targeted(false)
		target_animal = found
		if is_instance_valid(target_animal):
			target_animal.set_targeted(true)
		target_changed.emit(target_animal)

func _ray_hit(distance: float = 5.0) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(
		camera.global_position,
		camera.global_position + -camera.global_transform.basis.z * distance
	)
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)

func break_target() -> void:
	var hit := _ray_hit()
	if hit.is_empty():
		return
	var collider = hit.collider
	if collider is StaticBody3D:
		var block_pos := Vector3i(
			roundi(collider.global_position.x),
			roundi(collider.global_position.y),
			roundi(collider.global_position.z)
		)
		world.break_block(block_pos)

func place_target() -> void:
	var hit := _ray_hit()
	if hit.is_empty():
		return
	var point: Vector3 = hit.position + hit.normal * 0.51
	var block_pos := Vector3i(roundi(point.x), roundi(point.y), roundi(point.z))
	if global_position.distance_to(Vector3(block_pos) + Vector3(0.5, 0.5, 0.5)) < 1.15:
		return
	world.place_block(block_pos, inventory[selected_block])

func interact_target() -> void:
	var hit := _ray_hit(4.0)
	if hit.is_empty():
		return
	var collider = hit.collider
	if collider is StaticBody3D and (collider.has_meta("door") or collider.has_meta("window")):
		var is_open: bool = collider.get_meta("open", false)
		collider.set_meta("open", not is_open)
		var swing := PI * 0.5 if collider.has_meta("door") else PI * 0.35
		collider.rotation.y += swing if not is_open else -swing

func start_petting() -> void:
	if petting or not is_instance_valid(target_animal):
		return
	if global_position.distance_to(target_animal.global_position) > 1.9:
		status_changed.emit("Подойди ближе к животному")
		return
	var hit := _ray_hit(3.0)
	if hit.is_empty() or hit.collider != target_animal:
		status_changed.emit("Посмотри на животное")
		return
	petting = true
	pet_time = 0.0
	pet_target = target_animal
	pet_target.set_petting(true)
	hand.visible = true
	arm.visible = true
	status_changed.emit("Гладим животное")

func stop_petting() -> void:
	if not petting:
		return
	petting = false
	pet_time = 0.0
	hand.visible = false
	arm.visible = false
	body_pivot.rotation.x = 0.0
	if is_instance_valid(pet_target):
		pet_target.set_petting(false)
		pet_target.set_targeted(target_animal == pet_target)
	pet_target = null
	status_changed.emit("")

func select_block(index: int) -> void:
	selected_block = clampi(index, 0, inventory.size() - 1)
