extends RefCounted
## One gesture at a time, in notebook space. Never synthesize OS input.
## Discrete changes all go through the same puzzle actions as the keyboard.
const B := preload("res://scripts/BenchPuzzle.gd")
const PAIRS := [B.Mode.SAMPLES,B.Mode.ORDER,B.Mode.POUR,B.Mode.PRINT,B.Mode.LEDGER,B.Mode.SPLICE]
const TURN := [B.Mode.DIAL,B.Mode.GEAR,B.Mode.TUNER]
const DRUM := Vector2(653.,503.)
const LEFT := 317.
const STEP := 53.
const ROWS := [381.,506.,631.]
var slot := -1
var source := Vector2.ZERO
var pointer := Vector2.ZERO
var moved := false
var turns := 0.
var last_angle := 0.
var deferred_click := false
var previous_count := -1
var last_end := 0
var drop := -1
var flow_from := -1
var flow_to := -1
var flow_age := 1.
var before: Array = []

func cancel() -> void:
	slot = -1
	drop = -1
	turns = 0.
	deferred_click = false
	moved = false
	last_end = 0
	previous_count = -1

func clear() -> void:
	cancel()
	flow_age = 1.
	flow_from = -1
	flow_to = -1
	before.clear()

func tick(dt: float) -> bool:
	if flow_age>=1.:
		return false
	flow_age = minf(1.,flow_age+dt/.51)
	return true

func pouring(m: BenchPuzzle,to: int) -> void:
	if m.mode!=B.Mode.POUR or m.from<0 or m.from==to or not GameOptions.values.motion:
		return
	if m.digits[m.from]<=0 or m.digits[to]>=B.CAPACITY[to]:
		return
	flow_from = m.from
	flow_to = to
	flow_age = 0.
	before = m.digits.duplicate()

static func _hit(ui,at: Vector2) -> int:
	var key: String = ui._test(at)
	if not key.begins_with("v") or not key.substr(1).is_valid_int():
		return -1
	return key.substr(1).to_int()

func _start(ui,m: BenchPuzzle,at: Vector2) -> bool:
	cancel()
	var i := _hit(ui,at)
	if i<0:
		return false
	var pickup := m.mode in PAIRS or (m.mode==B.Mode.WINCH and i<3)
	var turn := m.mode in TURN or (m.mode==B.Mode.WINCH and i==6 and m.assembled())
	var lever := m.mode==B.Mode.PUMP and i==0
	if not pickup and not turn and not lever and m.mode!=B.Mode.ABACUS:
		return false
	if pickup and m.from>=0:
		# Second click of a keyboard or pointer selection, no drag required.
		return false
	source = (at-ui.anchor)/ui.zoom
	pointer = source
	slot = i
	m.selected = i
	last_angle = (pointer-DRUM).angle()
	deferred_click = turn or lever
	if pickup:
		ui._act("v"+str(i))
		if m.from!=i:
			cancel()
			return true
	elif m.mode==B.Mode.ABACUS:
		_beads(ui,m)
	ui.mouse_default_cursor_shape = Control.CURSOR_DRAG
	ui.queue_redraw()
	return true

func _beads(ui,m: BenchPuzzle) -> void:
	var desired := clampi(roundi((pointer.x-LEFT)/STEP),0,9)
	if previous_count==desired:
		return
	previous_count = desired
	m.set_beads(slot,desired)
	ui._bad = false
	ui._tone("switch",-18.)
	ui._save_puzzle()
	ui.changed.emit()

func _step(ui,m: BenchPuzzle) -> void:
	if m.mode==B.Mode.ABACUS:
		_beads(ui,m)
	elif m.mode==B.Mode.PUMP:
		# Large pointer deltas can skip the midpoint. Count each end once,
		# including the stroke that trips the overpressure safety release.
		var end := 1 if pointer.y>586. else (-1 if pointer.y<449. else 0)
		if end!=0 and end!=last_end:
			last_end = end
			if not m.valid() and end==(1 if m.digits[0]==0 else -1):
				ui._act("v0")
	elif m.mode==B.Mode.WINCH and slot==6:
		var v := pointer-DRUM
		if v.length()>34.:
			turns += angle_difference(last_angle,v.angle())
			last_angle = v.angle()
			while absf(turns)>=TAU/12.-.0001:
				var d := 1 if turns>0. else -1
				ui._act("v6",d)
				turns -= d*TAU/12.
	elif m.mode in TURN:
		var amount := (source.y-pointer.y)/23.
		var steps := clampi(int(amount),-30,30)
		for j in absi(steps):
			ui._act("v"+str(slot),1 if steps>0 else -1)
		source.y -= float(steps)*23.

func _finish(ui,m: BenchPuzzle,at: Vector2) -> void:
	var target := _hit(ui,at)
	if not moved and deferred_click:
		var dir := 1
		if m.mode in TURN and pointer.y>ui.hot["v"+str(slot)].get_center().y+47.:
			dir = -1
		ui._act("v"+str(slot),dir)
	elif moved and m.from==slot:
		if target>=0 and target!=slot and (m.mode!=B.Mode.WINCH or target in [3,4,5]):
			ui._act("v"+str(target))
		m.from = -1
	cancel()
	ui.hover = ui._test(at)
	ui.mouse_default_cursor_shape = Control.CURSOR_ARROW
	ui.queue_redraw()

func handle(ui,event: InputEvent) -> bool:
	var m:BenchPuzzle = ui.puzzle
	if not m:
		return false
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.pressed:
			return _start(ui,m,event.position)
		if slot>=0:
			_finish(ui,m,event.position)
			return true
	if slot<0:
		return false
	if event is InputEventMouseMotion:
		if (event.button_mask&MOUSE_BUTTON_MASK_LEFT)==0:
			cancel()
			return false
		pointer = (event.position-ui.anchor)/ui.zoom
		moved = moved or pointer.distance_to(source)>5.
		if moved:
			drop = _hit(ui,event.position)
			ui.hover = "v"+str(drop) if drop>=0 else ""
			_step(ui,m)
			ui.queue_redraw()
		return true
	if event is InputEventKey and event.pressed or event is InputEventMouseButton and event.pressed:
		cancel()
	return false
