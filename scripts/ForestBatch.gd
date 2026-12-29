@tool
extends MultiMeshInstance3D
## DummyRenderingServer does not retain instance transforms during a headless
## bake. Store the 3 x 4 rows explicitly and upload one GPU buffer per sector.
@export var poses := PackedFloat32Array()
func _ready() -> void:
	if multimesh != null and poses.size() == multimesh.instance_count*12:
		multimesh.buffer = poses
