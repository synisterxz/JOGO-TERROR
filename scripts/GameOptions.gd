class_name GameOptions
extends RefCounted

const FILE := "user://preferences.cfg"
const DEFAULTS := {
	"pt": true, "volume": 85, "music": 70, "sensitivity": 100, "exposure": 100,
	"motion": true, "flashes": true, "reflections": true, "lod": true, "muted": false
}
const LIMITS := {"volume": Vector2i(0,100), "music": Vector2i(0,100), "sensitivity": Vector2i(25,250), "exposure": Vector2i(65,160)}
static var values := DEFAULTS.duplicate()
static var loaded := false

static func read() -> void:
	if loaded:
		return
	loaded = true
	var config := ConfigFile.new()
	if config.load(FILE) == OK:
		for key in values:
			var v: Variant = config.get_value("game",key,DEFAULTS[key])
			if typeof(v) != typeof(DEFAULTS[key]):
				continue
			values[key] = clampi(v,LIMITS[key].x,LIMITS[key].y) if key in LIMITS else v
	apply_volume()

static func apply_volume() -> void:
	AudioServer.set_bus_mute(0, values.muted or values.volume == 0)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.001,values.volume*.01)))
	var music_bus := AudioServer.get_bus_index(&"Music")
	if music_bus>=0:
		AudioServer.set_bus_mute(music_bus,values.music==0)
		AudioServer.set_bus_volume_db(music_bus,linear_to_db(maxf(.001,values.music*.01)))

static func change(key: String, increment := 1) -> void:
	if key == "reset":
		var language: bool = values.pt
		values = DEFAULTS.duplicate()
		values.pt = language
	elif key in LIMITS:
		values[key] = clampi(values[key]+5*increment, LIMITS[key].x, LIMITS[key].y)
		if key == "volume":
			values.muted = false
	elif key in values:
		values[key] = not values[key]
	apply_volume()
	var config := ConfigFile.new()
	for property in values:
		config.set_value("game",property,values[property])
	if config.save(FILE) != OK:
		push_warning("Unable to save preferences in user://")

static func text(en: String, br: String) -> String:
	return br if values.pt else en

static func full_screen() -> void:
	var mode := DisplayServer.window_get_mode()
	var large := mode in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if large else DisplayServer.WINDOW_MODE_FULLSCREEN)
