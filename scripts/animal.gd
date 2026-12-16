extends CharacterBody3D
class_name PeacefulAnimal

@export var animal_kind := "cow"
var stopped := false
var petting := false
var targeted := false
var wander_time := 0.0
var wander_dir := Vector3.ZERO
var body_mesh: MeshInstance3D
var head_mesh: MeshInstance3D
var leg_nodes: Array[MeshInstance3D] = []

func _ready() -> void:
	var colors := {"cow": Color(0.82, 0.80, 0.72), "pig": Color(0.88, 0.48, 0.52), "sheep": Color(0.88, 0.88, 0.82)}
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colors.get(animal_kind, Color.WHITE)
	body_mesh = MeshInstance3D.new()
	var body_box := BoxMesh.new()
	body_box.size = Vector3(0.85, 0.65, 1.15)
	body_mesh.mesh = body_box
	body_mesh.material_override = mat
	body_mesh.position.y = 0.72
	add_child(body_mesh)

	head_mesh = MeshInstance3D.new()
	var head_box := BoxMesh.new()
	head_box.size = Vector3(0.48, 0.48, 0.48)
	head_mesh.mesh = head_box
	head_mesh.material_override = mat
	head_mesh.position = Vector3(0, 0.82, -0.68)
	add_child(head_mesh)

	var legs_mat := StandardMaterial3D.new()
	legs_mat.albedo_color = Color(0.25, 0.2, 0.16)
	for x in [-0.25, 0.25]:
		for z in [-0.38, 0.38]:
			var leg := MeshInstance3D.new()
			var leg_box := BoxMesh.new()
			leg_box.size = Vector3(0.16, 0.5, 0.16)
			leg.mesh = leg_box
			leg.material_override = legs_mat
			leg.position = Vector3(x, 0.25, z)
			add_child(leg)
			leg_nodes.append(leg)

	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.35
	collision.shape = shape
	collision.position.y = 0.68
	add_child(collision)

func _physics_process(delta: float) -> void:
	if stopped or petting or targeted:
		velocity.x = move_toward(velocity.x, 0.0, 7.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 7.0 * delta)
	else:
		wander_time -= delta
		if wander_time <= 0.0:
			wander_time = randf_range(2.0, 5.0)
			wander_dir = Vector3(randf_range(-1.0, 1.0), 0, randf_range(-1.0, 1.0)).normalized()
		velocity.x = wander_dir.x * 0.45
		velocity.z = wander_dir.z * 0.45
		if wander_dir.length() > 0.1:
			rotation.y = lerp_angle(rotation.y, atan2(-wander_dir.x, -wander_dir.z), delta * 2.0)
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0.0
	move_and_slide()

func set_targeted(value: bool) -> void:
	targeted = value
	stopped = value or petting

func set_petting(value: bool) -> void:
	petting = value
	stopped = value or targeted
