extends Area3D

@export var burst_strength = 500.0

func _on_body_exited(body: Node3D) -> void:
	if body.name == "RigidBody":
		body.linear_velocity = Vector3.ZERO
		var direction = body.position.direction_to(Vector3.ZERO)
		body.apply_impulse(direction * burst_strength)