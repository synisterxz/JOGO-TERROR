extends SceneTree
func _init() -> void:
	var requested := OS.get_cmdline_user_args()
	var jobs := {
		"Watchman":["CreatureForge","watchman"],
		"Lock":["LockForge","bake"],
		"Hound":["CreatureForge","hound"],
		"Sidearm":["WeaponForge","weapon"],
		"Holster":["WeaponForge","holster"],
		"Torch":["WeaponForge","torch"],
		"Sanctuary":["LampForge","sanctuary"],
		"Callbox":["LineForge","callbox"],
		"Token":["LineForge","token"],
		"TossHand":["LineForge","glove"],
		"Listener":["ListenerForge","listener"]
	}
	for id in jobs:
		if not requested.is_empty() and id not in requested:
			continue
		var job:Array = jobs[id]
		var model:Script = load("res://tools/"+job[0]+".gd")
		if not model or not model.can_instantiate():
			quit(1)
			return
		var baker:RefCounted = model.new()
		if not baker.has_method(job[1]):
			printerr("Missing builder ",id)
			quit(1)
			return
		baker.call(job[1])
	quit()
