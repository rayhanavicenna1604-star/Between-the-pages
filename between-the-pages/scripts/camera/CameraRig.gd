extends Node3D
## Follows a target smoothly on the X/Z plane. The Camera3D child keeps its fixed
## angled, orthographic diorama view; only this rig node moves.

## Path to the node to follow (set in the Inspector or in the scene that instances this rig).
@export_node_path("Node3D") var target_path: NodePath

var target: Node3D

## How quickly the rig catches up. Higher = tighter, lower = floatier.
@export var follow_speed: float = 6.0


func _ready() -> void:
	target = get_node_or_null(target_path) as Node3D
	if target == null:
		push_warning("CameraRig: no valid target_path set, so the camera will not follow anything.")

	# Start already centered on the target so there is no swoop at the beginning.
	if target:
		global_position = _target_position()


func _process(delta: float) -> void:
	if target == null:
		return
	# Frame-rate independent smoothing.
	var weight := 1.0 - exp(-follow_speed * delta)
	global_position = global_position.lerp(_target_position(), weight)


func _target_position() -> Vector3:
	# Follow on X/Z only; keep the rig's own height so the view never bobs.
	return Vector3(target.global_position.x, global_position.y, target.global_position.z)
