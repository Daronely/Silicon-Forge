class_name Preferences
extends RefCounted

const FILE:="user://settings.cfg"
const SIZES:=[Vector2i(1024,640),Vector2i(1280,800),Vector2i(1440,900),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440)]
var fa:=true
var full:=false
var resolution:=1
var volume:=2
var music:=45
var shadows:=true

func _init() -> void:
	var config:=ConfigFile.new()
	if config.load(FILE)==OK:
		for k in ["fa","full","resolution","volume","music","shadows"]:
			set(k,config.get_value("options",k,get(k)))
	resolution=clampi(resolution,0,SIZES.size()-1)
	volume=clampi(volume,0,4)
	music=clampi(music,0,100)

func apply(window:Window,save:bool=true) -> void:
	if save:
		var config:=ConfigFile.new()
		for k in ["fa","full","resolution","volume","music","shadows"]:
			config.set_value("options",k,get(k))
		config.save(FILE)
	if DisplayServer.get_name()=="headless": return
	window.mode=Window.MODE_FULLSCREEN if full else Window.MODE_WINDOWED
	if not full:
		var usable:=DisplayServer.screen_get_usable_rect(window.current_screen).size
		var requested:Vector2i=SIZES[resolution]
		var scale:=minf(1.0,minf(float(usable.x)/requested.x,float(usable.y-42)/requested.y))
		window.size=Vector2i(Vector2(requested)*scale) if scale>0 else requested
		window.move_to_center()
	AudioServer.set_bus_mute(0,volume==0)
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.01,volume*.25)))
