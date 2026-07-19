extends Node


func get_collision_aabb_volume(collision: CollisionShape3D) -> float:
	var shape = collision.shape
	if shape:
		var aabb = AABB()
		for face in shape.get_faces():
			aabb = aabb.expand(face)
		return aabb.get_volume();
	else: return 0;

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var children = get_children()
	var highest_volume = 0
	var highest_name = ""
	for child in children:
			var bodyCollision = child.find_child("CollisionShape3D") as CollisionShape3D
			if bodyCollision:
				var volume = get_collision_aabb_volume(bodyCollision)
				if volume > highest_volume:
					highest_volume = volume
					highest_name = child.name

	print(highest_volume)
	print(highest_name)

	pass # Replace with function body.
