class_name Interface
extends Node3D

const GREEN:="56edc5"
const GOLD:="ffb273"
const WHITE:="f2f6ff"
const FADE:="a8bbd7"
const BG:="122138f7"
const FONT:=preload("res://assets/Vazirmatn.ttf")
var hud:=CanvasLayer.new()
var prefs:=Preferences.new()
var notice:=""
var sound:=AudioStreamPlayer.new()
var heavy:=FontVariation.new()

func setup() -> void:
	add_child(hud)
	add_child(sound)
	heavy.base_font=FONT
	heavy.variation_embolden=.5
	prefs.apply(get_window(),false)

func tx(en:String,fa:String) -> String:
	return fa if prefs.fa else en

func beep(freq:float) -> void:
	if DisplayServer.get_name()=="headless": return
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate=22050
	var data:=PackedByteArray()
	for i in 2400: data.append(int(38*sin(TAU*freq*i/22050.0)*(1-i/2400.0)) & 255)
	wav.data=data
	sound.stream=wav
	sound.play()

func style(color:String,radius:int=10,outline:String="") -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=Color(color)
	s.set_corner_radius_all(radius)
	if outline:
		s.set_border_width_all(1)
		s.border_color=Color(outline)
	return s

func panel(x:int,y:int,w:int,h:int,pad:int=20,color:String=BG) -> VBoxContainer:
	var p:=Panel.new()
	hud.add_child(p)
	p.position=Vector2(x,y)
	p.size=Vector2(w,h)
	p.add_theme_stylebox_override("panel",style(color,18,"344763" if color==BG else ""))
	var v:=VBoxContainer.new()
	p.add_child(v)
	v.layout_direction=Control.LAYOUT_DIRECTION_RTL if prefs.fa else Control.LAYOUT_DIRECTION_LTR
	v.position=Vector2(pad,pad)
	v.size=Vector2(w-2*pad,h-2*pad)
	v.add_theme_constant_override("separation",9)
	return v

func row(parent:Control) -> HBoxContainer:
	var h:=HBoxContainer.new()
	parent.add_child(h)
	h.add_theme_constant_override("separation",7)
	return h

func space(parent:Control,height:int) -> void:
	var c:=Control.new()
	c.custom_minimum_size.y=height
	parent.add_child(c)

func line(parent:Control) -> void:
	var c:=ColorRect.new()
	c.color=Color("324460")
	c.custom_minimum_size.y=1
	parent.add_child(c)

func label(parent:Control,msg:String,px:int=17,color:String=WHITE,bold:bool=false) -> Label:
	var l:=Label.new()
	l.text=msg
	l.add_theme_font_override("font",heavy if bold else FONT)
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",Color(color))
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l

func metric(v:Control,key:String,value:String,color:String=WHITE) -> void:
	var h:=row(v)
	label(h,key,16,FADE)
	label(h,value,17,color,true).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT

func button(parent:Control,msg:String,action:Callable,primary:bool=false,tip:String="",height:int=43,px:int=17,rebuild:bool=true) -> Button:
	var btn:=Button.new()
	btn.text=msg
	btn.tooltip_text=tip
	btn.custom_minimum_size.y=height
	btn.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	btn.add_theme_font_override("font",heavy if primary else FONT)
	btn.add_theme_font_size_override("font_size",px)
	btn.add_theme_color_override("font_disabled_color",Color("ffd095"))
	btn.add_theme_stylebox_override("disabled",style("2b3345"))
	btn.add_theme_stylebox_override("normal",style(GREEN if primary else "213451",10,"" if primary else "314868"))
	btn.add_theme_stylebox_override("hover",style("8ffbdc" if primary else "314c6e",10,GREEN))
	btn.add_theme_stylebox_override("pressed",style("41b8a2"))
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		btn.add_theme_color_override(state,Color("0b2230" if primary else WHITE))
	parent.add_child(btn)
	btn.pressed.connect(func()->void:
		notice=""
		action.call()
		beep(720 if notice.is_empty() else 440)
		if rebuild: refresh())
	return btn

func refresh() -> void:
	pass
