extends CharacterBody3D
class_name PeacefulAnimal

@export var animal_kind := "cow"
var stopped := false
var petting := false
var wander_time := 0.0
var wander_dir := Vector3.ZERO
var body_mesh: MeshInstance3D

func _ready() -> void:
	var colors = {"cow":Color(0.82,0.80,0.72), "pig":Color(0.88,0.48,0.52), "sheep":Color(0.88,0.88,0.82)}
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colors.get(animal_kind, Color.WHITE)
	body_mesh = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.85,0.65,1.15)
	body_mesh.mesh = bm
	body_mesh.material_override = mat
	body_mesh.position.y = 0.72
	add_child(body_mesh)
	var head := MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.48,0.48,0.48)
	head.mesh = hm
	head.material_override = mat
	head.position = Vector3(0,0.82,-0.68)
	add_child(head)
	var legs_mat := StandardMaterial3D.new()
	legs_mat.albedo_color = Color(0.25,0.2,0.16)
	for x in [-0.25,0.25]:
		for z in [-0.38,0.38]:
			var leg := MeshInstance3D.new()
			var lm := BoxMesh.new()
			lm.size = Vector3(0.16,0.5,0.16)
			leg.mesh = lm
			leg.material_override = legs_mat
			leg.position = Vector3(x,0.25,z)
			add_child(leg)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.35
	collision.shape = shape
	collision.position.y = 0.68
	add_child(collision)

func _physics_process(delta: float) -> void:
	if stopped or petting:
		velocity.x = move_toward(velocity.x,0,5*delta)
		velocity.z = move_toward(velocity.z,0,5*delta)
	else:
		wander_time -= delta
		if wander_time <= 0:
			wander_time = randf_range(2.0,5.0)
			wander_dir = Vector3(randf_range(-1,1),0,randf_range(-1,1)).normalized()
		velocity.x = wander_dir.x * 0.55
		velocity.z = wander_dir.z * 0.55
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		velocity.y = 0
	move_and_slide()

func set_petting(value: bool) -> void:
	petting = value
	stopped = value
