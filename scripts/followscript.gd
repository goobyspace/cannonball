extends Camera3D
@export var rigidbody: RigidBody3D;
var collisionShape: CollisionShape3D;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !rigidbody:
		push_error("no rigidbody assigned")
	collisionShape = rigidbody.find_child("Shape");

func get_volume(radius) -> float:
	return ((4.0 / 3.0) * PI * pow(radius, 3))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	var volumeSize = get_volume(collisionShape.shape.radius)
	position = Vector3(rigidbody.position.x, 6 + (volumeSize / 2), rigidbody.position.z + (1 + (volumeSize / 4)))
