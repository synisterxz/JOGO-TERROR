class_name FieldBook
extends Control
## Shared menu sheets. The HUD supplies a paused player and a cassette transport.
signal selected(action: String)
signal options_changed
var page := ""
var summary := ""
var chapter_times := ""
var _buttons: Array[MenuChoice] = []
var _visited: Array[String] = []
var _zoom := 1.0
var _fade := 1.0
const Art := preload("res://scripts/RelicArt.gd")
var saved_game:ActState
const PANEL := Vector2(880,928)
const X := 440.0
const DUO := [
	["Move", "Mover", "W A S D"], ["Look", "Olhar", "MOUSE"],
	["Sprint", "Correr", "SHIFT"], ["Crouch", "Agachar", "CTRL  /  C"],
	["Interact / Lead", "Interagir / Pista", "E  /  Q"], ["Flashlight", "Lanterna", "F"],
	["Replace battery", "Trocar pilha", "B"], ["Force or expose • hold","Forçar ou revelar • segure","X"],
	["Equip / Reload","Sacar ou guardar / Recarregar","1  /  R"],
	["Aim / Fire","Mirar / Atirar","RMB  /  LMB","DIR  /  ESQ"],
	["Stun the Lock • aim at the mask","Atordoar o Ferrolho • mire na máscara","V"],
	["Toss coin • hold to aim","Jogar moeda • segure para mirar","G"],
	["Notes / Bag / Map", "Caderno / Itens / Mapa", "TAB  /  I  /  M"],
	["Pause", "Pausar", "ESC  /  P"], ["Full screen", "Tela cheia", "F11"]
]
const SETTINGS := [
	["pt","Language","Idioma"], ["volume","Master volume","Volume geral"],
	["music","Music","Música"],
	["sensitivity","Mouse sensitivity","Sensibilidade do mouse"], ["exposure","Brightness","Brilho"],
	["motion","Camera motion","Movimento de câmera"], ["flashes","Flashes","Clarões"],
	["reflections","Planar reflections","Reflexos planares"],
	["lod","Distant detail","Detalhe à distância"]
]

func _ready() -> void:
	hide()
	resized.connect(_arrange)
	mouse_filter = Control.MOUSE_FILTER_STOP

func open(name_of_page: String) -> void:
	_visited.clear()
	_display(name_of_page)

func close() -> void:
	page = ""
	_visited.clear()
	hide()
	_clear()

func back() -> void:
	if not _visited.is_empty():
		var old := page
		_display(_visited.pop_back(),old)
	elif page == "ending":
		selected.emit("stay")
	else:
		selected.emit("close")

func _clear() -> void:
	for b in _buttons:
		b.hide()
		b.queue_free()
	_buttons.clear()

func _button(key: String, en: String, pt: String, y: float, kind := MenuChoice.Kind.MAIN,
		width := 696.0, x := X, h := 66.0) -> MenuChoice:
	var btn := MenuChoice.make(self,key,GameOptions.text(en,pt),kind,_act)
	btn.set_meta("center",Vector2(x,y))
	btn.size = Vector2(width,h)
	_buttons.append(btn)
	return btn

func _arrange() -> void:
	_zoom = clampf(minf(size.y/1030.0,size.x/1002.0),.1,2.4)
	for b in _buttons:
		var v: Vector2 = b.get_meta("center")
		b.scale = Vector2.ONE*_zoom
		b.position = (size*.5 + (v-(b.size+PANEL)*.5)*_zoom).round()
	queue_redraw()

func _display(next: String, focus := "") -> void:
	_clear()
	if page != next:
		_fade = 0.0
	page = next
	show()
	match page:
		"pause":
			_button("close","Resume","Continuar",318)
			_button("journal","Notebook","Caderno",397)
			_button("controls","Controls","Controles",476)
			_button("options","Options","Opções",555)
			_button("return","Main menu","Menu principal",634)
		"controls":
			_button("back","Back","Voltar",834)
		"options":
			for i in SETTINGS.size():
				var setting: Array = SETTINGS[i]
				var btn := _button(setting[0],setting[1],setting[2],202+i*57.0,MenuChoice.Kind.SETTING,690,X,54)
				_read_value(btn)
			_button("reset","Restore defaults","Restaurar padrões",754,MenuChoice.Kind.COMPACT)
			_button("back","Back","Voltar",834)
		"return":
			_button("back","Cancel","Cancelar",544)
			_button("quit","Return to menu","Voltar ao menu",622)
		"choose":
			saved_game = ActState.new()
			if ActState.practice or not saved_game.recover():
				saved_game = null
			_button("continue","Continue","Continuar",368)
			_button("new","New game","Novo jogo",459)
			_button("back","Back","Voltar",834)
		"replace":
			_button("back","Cancel","Cancelar",549)
			_button("new_game","Start over","Recomeçar",638)
		"ending":
			_button("stay","Keep exploring","Continuar explorando",588)
			_button("quit","Main menu","Menu principal",669)
	_arrange()
	var first := _buttons[0]
	for i in _buttons.size():
		var b := _buttons[i]
		b.focus_neighbor_top = b.get_path_to(_buttons[posmod(i-1,_buttons.size())])
		b.focus_neighbor_bottom = b.get_path_to(_buttons[(i+1)%_buttons.size()])
		if focus == b.action:
			first = b
	first.grab_focus()
	first.lit = 1.0
	modulate.a = .80+.20*_fade

func _read_value(btn: MenuChoice) -> void:
	var key := btn.action
	if key == "pt":
		btn.value = GameOptions.text("English","Português")
	elif key=="lod":
		btn.value = GameOptions.text("Automatic","Automático") if GameOptions.values.lod else GameOptions.text("Maximum","Máximo")
	elif key in GameOptions.LIMITS:
		btn.value = str(GameOptions.values[key])+"%"
		if key == "volume" and GameOptions.values.muted:
			btn.value = GameOptions.text("Muted","Sem som")
	else:
		btn.value = GameOptions.text("On","Sim") if GameOptions.values[key] else GameOptions.text("Off","Não")
	btn.accessibility_name = btn.caption+"  "+btn.value
	btn.queue_redraw()

func _act(action: String, direction: int) -> void:
	if action in GameOptions.DEFAULTS or action == "reset":
		GameOptions.change(action,direction)
		options_changed.emit()
		if action == "pt" or action == "reset":
			_display(page,action)
		else:
			for b in _buttons:
				if b.action == action:
					_read_value(b)
		return
	match action:
		"back":
			back()
		"new":
			_visited.append(page)
			_display("replace")
		"return","controls","options":
			_visited.append(page)
			_display(action)
		_:
			selected.emit(action)

func _process(dt: float) -> void:
	if not visible:
		return
	if _fade < 1.0:
		_fade = minf(1.0,_fade+dt*6.0)
		modulate.a = .80+.20*_fade

func _header() -> String:
	match page:
		"pause": return GameOptions.text("Paused","Pausa")
		"choose": return GameOptions.text("Return","Retomar")
		"replace": return GameOptions.text("New game","Novo jogo")
		"controls": return GameOptions.text("Controls","Controles")
		"options": return GameOptions.text("Options","Opções")
		"return": return GameOptions.text("Leave the house?","Sair do sítio?")
		"ending": return GameOptions.text("The homecoming","A volta para casa")
	return ""

func _prose(lines: Array, y: float, px := 36, interval := 46) -> void:
	for msg in lines:
		Letterpress.line(self,Vector2(X,y),msg,px,Letterpress.CREAM,Letterpress.ITALIC,520)
		y += interval

func _draw() -> void:
	if page.is_empty():
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color(.006,.018,.026,.72))
	draw_set_transform((size-PANEL*_zoom)*.5,0,Vector2.ONE*_zoom)
	Art.skin(self,Rect2(Vector2.ZERO,PANEL))
	var gold := Letterpress.GOLD
	if page in ["pause","choose","replace","return","ending"]:
		var art := Art.Mark.RAVEN if page=="pause" else (Art.Mark.HARE if page=="ending" else Art.Mark.MANOR)
		Art.etch(self,art,Rect2(62,649,225,211),Color(gold,.12 if page!="ending" else .08))
		Art.etch(self,Art.Mark.KEY,Rect2(668,45,127,129),Color(gold,.12))
	var title := _header().to_upper()
	Letterpress.line(self,Vector2(X,115),title,46,Letterpress.CREAM,Letterpress.TITLE,500,4)
	Art.flourish(self,Vector2(X,158),217.,Color(gold,.81))
	match page:
		"pause":
			Art.locket(self,Vector2(X,226),.95,gold)
			Letterpress.line(self,Vector2(X,769),"SANTA MÔNICA     /     14 NOV 2026",17,Letterpress.FOG,Art.TYPE,510,2)
			Letterpress.line(self,Vector2(X,814),GameOptions.text("ACT I     /     THE HOMECOMING","ATO I     /     A VOLTA PARA CASA"),17,gold,Letterpress.BODY,540,5)
		"controls":
			for i in DUO.size():
				var y := 197+i*39
				var entry: Array = DUO[i]
				Letterpress.line(self,Vector2(103,y),GameOptions.text(entry[0],entry[1]),24,Letterpress.FOG,Letterpress.BODY,510,0,HORIZONTAL_ALIGNMENT_LEFT)
				var cap:String = entry[3] if entry.size()>3 and GameOptions.values.pt else entry[2]
				var width := maxf(33.,Letterpress.face(Letterpress.BODY,670,1).get_string_size(cap,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+18.)
				Art.keycap(self,Vector2(778.-width*.5,y-8.),cap)
				draw_line(Vector2(102,y+19),Vector2(778,y+19),Color(gold,.17),1.1)
		"choose":
			_prose([GameOptions.text("A checkpoint is available.","Você tem uma partida salva.")],266)
			Art.etch(self,Art.Mark.TAPE,Rect2(356,518,168,119),Color(gold,.74))
			if saved_game:
				var place := GameOptions.text("On the road","Na estrada")
				if saved_game.indoors():
					place = GameOptions.text("Upstairs","Andar de cima") if saved_game.upper else GameOptions.text("Ground floor","Térreo da casa")
				elif saved_game.has("gate"):
					place = GameOptions.text("The grounds","Quintal do sítio")
				Letterpress.line(self,Vector2(X,690),place+"   /   "+saved_game.time_label(),23,gold,Art.TYPE,570,1)
				Letterpress.line(self,Vector2(X,735),"%02d  /  14    "%saved_game.found_count()+GameOptions.text("Field finds","Achados do sítio"),21,Letterpress.FOG)
			else:
				_prose([GameOptions.text("The homecoming","A volta para casa")],720)
		"options":
			Letterpress.line(self,Vector2(X,709),GameOptions.text("Use left and right to adjust","Use as setas para ajustar"),17,Letterpress.FOG,Letterpress.BODY,550,1)
			Letterpress.line(self,Vector2(X,886),GameOptions.text("VERSION  ","VERSÃO  ")+str(ProjectSettings.get_setting("application/config/version")),17,gold,Art.TYPE,520,2)
		"replace":
			Art.locket(self,Vector2(X,758),1.,gold)
			_prose(["Uma nova partida vai substituir","o progresso salvo neste computador."] if GameOptions.values.pt else ["Starting over replaces the progress","saved on this computer."],327,38,48)
		"return":
			Art.locket(self,Vector2(X,758),1.,gold)
			_prose(["Sua partida tem salvamento automático.","Você pode voltar pelo menu principal."] if GameOptions.values.pt else ["Progress saves automatically.","Continue from the main menu."],323,37,48)
		"ending":
			Letterpress.line(self,Vector2(X,245),GameOptions.text("END OF ACT I","FIM DO ATO I"),19,gold,Letterpress.BODY,600,5)
			if GameOptions.values.pt:
				_prose(["Os passos pararam no último degrau.","Depois, lá de cima, ouvi o clique","de um gravador entrando em pausa."],318)
			else:
				_prose(["The footsteps stopped at the top.","Then I heard the click of a tape","recorder being paused upstairs."],318)
			Letterpress.line(self,Vector2(X,488),summary,20,gold,Letterpress.BODY,560,1)
			if chapter_times!="":
				Letterpress.line(self,Vector2(X,528),chapter_times,19,Letterpress.FOG,Letterpress.BODY,520)
			Art.etch(self,Art.Mark.TAPE,Rect2(348,717,186,128),Color(gold,.7))
