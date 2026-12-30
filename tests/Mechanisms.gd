extends SceneTree

static func operate(model: BenchPuzzle) -> bool:
	if model.mode==BenchPuzzle.Mode.LEDGER:
		for i in model.solution.size():
			for j in range(i,model.solution.size(),2):
				if model.digits[j]==model.solution[i]:
					if i!=j:
						model.press(i)
						model.press(j)
					break
		return model.valid()
	if model.mode==BenchPuzzle.Mode.THREAD:
		model.reset()
		for pin in model.solution:
			model.press(pin)
		return model.valid()
	if model.picture:
		var n := model.picture.count
		for i in n:
			for j in range(i,n):
				if model.digits[j]%n==i and i!=j:
					model.press(j)
					model.press(i)
					break
			if model.digits[i]>=n:
				model.press(i,-1)
		return model.valid()
	if model.archive:
		if not model.reel.ready:
			return false
		for item in 6:
			for slot in range(item,6):
				if model.digits[slot]%6==item and slot!=item:
					model.press(slot)
					model.press(item)
					break
			if model.digits[item]>=6:
				model.press(item,-1)
		return model.valid()
	match model.id:
		"rig":
			for slot in [1,3,0,4,2,5]:
				model.press(slot)
			for step in 12:
				model.press(6)
		"prime":
			for slot in [0,0,0,1]:
				model.press(slot)
		"fuel":
			for cup in [0,1,1,2,2,0,1,2,0,1,1,2,2,0]:
				model.press(cup)
		"north":
			for key in [0,2,3,5,7,8]:
				model.press(key)
		"well":
			for key in [0,0,2,2,2,3,3]:
				model.press(key)
		"chapel":
			for key in [0,1,2,3]:
				model.press(key)
		"seating","measure":
			for i in model.solution.size():
				if model.digits[i]!=model.solution[i]:
					model.press(i)
					model.press(model.digits.find(model.solution[i]))
		_:
			for i in model.solution.size():
				for presses in 26:
					if model.digits[i]==model.solution[i]:
						break
					model.press(i)
	return model.valid()

func _init() -> void:
	var failures := 0
	for key in BenchPuzzle.STOPS+CaseFile.ARCHIVE:
		var model := BenchPuzzle.new(key)
		if model.valid():
			printerr("Already solved ",key)
			failures += 1
		for pt in [true,false]:
			GameOptions.values.pt = pt
			for n in 3:
				model.help = n
				if model.guide().is_empty():
					failures += 1
		model.press(0)
		model.undo()
		model.reset()
		if not operate(model):
			printerr("No solution for ",key," ",model.digits)
			failures += 1
		var json := JSON.stringify(model.snapshot())
		var copy := BenchPuzzle.new(key,JSON.parse_string(json))
		if not copy.valid():
			printerr("Did not restore ",key," ",json," ",copy.digits)
			failures += 1
		print("CHECKED ",key," ",model.moves," moves")
	print("PUZZLES • ",BenchPuzzle.STOPS.size()," main • ",CaseFile.ARCHIVE.size()," archive • ",failures," failures")
	quit(1 if failures else 0)
