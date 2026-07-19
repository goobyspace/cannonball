extends Camera3D
@export var rigid_body: RigidBody3D
var collision_shape: CollisionShape3D
var base_radius: float = 0.0
@export_range(0.01, 1.0) var screen_percentage: float = 0.1

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !rigid_body:
		push_error("no rigid_body assigned")
	collision_shape = rigid_body.find_child("Shape");
	base_radius = collision_shape.shape.radius

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var half_fov_rad = (deg_to_rad(fov) / 2.0) * screen_percentage

	var target_distance = collision_shape.shape.radius / sin(half_fov_rad)
	var backward_direction = global_transform.basis.z.normalized()
	global_position = rigid_body.global_position + (backward_direction * target_distance)
