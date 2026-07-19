extends TextureProgressBar

@export var rigid_body: RigidBody3D
@export_range(0.1, 1.0) var fake_progress_value: float = 0.5

var target_volume: float = 626.506
var child_label: Label
var ship_found: bool = false

func _ready() -> void:
	if !rigid_body:
		push_error("assign rigidbody to progress bar")
	child_label = find_child("Label")

func _on_rigid_body_body_entered(body: Node3D) -> void:
	if body.get_parent().name == "ship-pirate-large":
		if (rigid_body.self_volume * rigid_body.size_fraction) >= target_volume:
			ship_found = true

func _process(_delta: float) -> void:
	value = pow(((rigid_body.self_volume * rigid_body.size_fraction) / target_volume), fake_progress_value) * 100
	if (rigid_body.self_volume * rigid_body.size_fraction) >= target_volume:
		if not ship_found:
			child_label.text = "Now eat the ship!"
		else:
			child_label.text = "You did it! Thank you for playing!"
