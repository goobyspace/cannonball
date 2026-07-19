extends RigidBody3D

@export var speed: float = 5.0
@export var size_fraction: float = 0.5
@export var radius_increase_fraction: float = 0.5
@export var audio: AudioStreamPlayer
var velocity = Vector3.ZERO

var target_position: Vector3 = Vector3.ZERO
var self_volume = 0
var collision_shape: CollisionShape3D
var pickups: Node3D
var is_launching: bool = false;

func _ready() -> void:
	collision_shape = find_child("Shape") as CollisionShape3D;
	if not collision_shape:
		push_error("No collision_shape found on player! Please add one")
	self_volume = get_volume(collision_shape.shape.radius)
	pickups = find_child("pickups")
	if not collision_shape:
		push_error("No pickups found on player! Please add the node")
	if not audio:
		push_error("Hey you forgot to assign the audio stream player")

func get_volume(radius) -> float:
	return (4.0 / 3.0) * PI * pow(radius, 3.0)

func get_radius(volume) -> float:
	return pow((3.0 * volume) / (4.0 * PI), 1.0 / 3.0)

func _physics_process(_delta):
	if is_launching: return
	update_target_position()
	
	var direction = global_position.direction_to(target_position)
	direction.y = 0
	
	if global_position.distance_to(target_position) > 0.5:
		velocity = direction * speed
	else:
		velocity = Vector3.ZERO
		
	apply_force(velocity)

	# safety check, the terrain is pretty thin in places so you can fall under with enough force
	if position.y <= 0:
		linear_velocity = Vector3.ZERO
		position.y = 10;

func get_collision_aabb_volume(collision: CollisionShape3D) -> float:
	var shape = collision.shape
	if shape:
		var aabb = AABB()
		for face in shape.get_faces():
			aabb = aabb.expand(face)
		return aabb.get_volume();
	else: return 0;

func increase_collision_volume(volume: float) -> void:
	var current_radius = collision_shape.shape.radius
	collision_shape.shape.radius = get_radius(self_volume + volume);
	position = Vector3(position.x, position.y + (collision_shape.shape.radius - current_radius), position.z)

	self_volume = get_volume(collision_shape.shape.radius)

func update_target_position():
	var camera = get_viewport().get_camera_3d()
	var mouse_pos = get_viewport().get_mouse_position()
	
	var ray_length = 1000
	var from = camera.project_ray_origin(mouse_pos)
	var to = from + camera.project_ray_normal(mouse_pos) * ray_length
	
	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to)
	var result = space_state.intersect_ray(query)
	
	if result:
		target_position = result.position

func _on_body_entered(_body: Node) -> void:
	var bodies = get_colliding_bodies()
	for body in bodies:
		if body.find_parent("objects"):
			var bodyCollision = body.find_child("CollisionShape3D") as CollisionShape3D
			if bodyCollision:
				var targetVolume = get_collision_aabb_volume(bodyCollision)
				if (self_volume * size_fraction) > targetVolume:
					var model = body.get_parent();
					var state = PhysicsServer3D.body_get_direct_state(get_rid())
					if state.get_contact_count() > 0:
						var contact_point = state.get_contact_local_position(0)
						model.global_position = contact_point
						audio.play()
						body.queue_free()
						model.reparent(pickups)
						model.look_at(self.position)
						increase_collision_volume(targetVolume)

# Helper function to rotate the basis based on the normal
func align_with_normal(xform: Transform3D, normal: Vector3) -> Transform3D:
	var new_z = xform.basis.z.cross(normal).normalized()
	var new_basis = Basis(new_z, normal, xform.basis.z).orthonormalized()
	return Transform3D(new_basis, xform.origin)
