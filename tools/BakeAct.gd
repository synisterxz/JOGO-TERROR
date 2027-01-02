extends SceneTree
## godot --headless --script res://tools/BakeAct.gd -- Landscape Roadside HouseInterior
func _init() -> void:
	var queue := OS.get_cmdline_user_args()
	if queue.is_empty():
		queue = PackedStringArray(["Landscape","Homestead","Roadside","HouseInterior","ManorForge"])
	for part in queue:
		var path := "res://tools/"+part+".gd"
		var builder = load(path)
		if not builder or not builder.can_instantiate():
			quit(1)
			return
		builder.new().bake()
	quit(0)
