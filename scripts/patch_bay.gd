class_name PatchBay
extends Control

signal feedback(ok:bool)
var site:Site
var fa:=true
var source:=-1
var pointer:=Vector2.ZERO
var wrong:=-1
var flash:=0.0
var pulse:=0.0
const PALETTE:=["ffa65f","90a8ff","5ce9c4","57c8ff","ef9bd0"]
const INK:="0a1424"
const FONT:=preload("res://assets/Vazirmatn.ttf")

func _ready() -> void:
	size=Vector2(950,420)
	mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND

func left(i:int) -> Vector2:
	return Vector2(218,52+79*i)

func right(j:int) -> Vector2:
	return Vector2(732,52+79*j)

func _process(delta:float) -> void:
	flash=maxf(0,flash-delta)
	pulse+=delta
	queue_redraw()

func attempt(i:int,j:int) -> bool:
	var ok:=site.wire(i,j)
	if not ok:
		wrong=j
		flash=.45
	source=-1
	feedback.emit(ok)
	return ok

func _gui_input(event:InputEvent) -> void:
	if event is InputEventMouseMotion: pointer=event.position
	if not event is InputEventMouseButton: return
	pointer=event.position
	if event.button_index==MOUSE_BUTTON_RIGHT:
		source=-1
		return
	if event.button_index!=MOUSE_BUTTON_LEFT: return
	if event.pressed:
		for i in 5:
			if site.required(i) and not site.cables[i] and pointer.distance_to(left(i))<39:
				source=i
				return
	if source>=0:
		for j in 5:
			if pointer.distance_to(right(j))<40:
				attempt(source,j)
				return

func cord(a:Vector2,z:Vector2,color:Color) -> void:
	var pts:=PackedVector2Array()
	var bend:=absf(a.x-z.x)*.41
	for i in 39:
		pts.append(a.bezier_interpolate(a+Vector2(bend,29),z+Vector2(-bend,29),z,i/38.0))
	draw_polyline(pts,Color("060c17"),15,true)
	draw_polyline(pts,color.darkened(.29),10,true)
	draw_polyline(pts,color,5,true)
	draw_circle(pts[int(pulse*22)%39],3,Color.WHITE)

func _draw() -> void:
	var inputs:=["برق کیس","برق مانیتور","خروجی تصویر","مودم وای‌فای","شبکه رک"] if fa else ["PC power","Display power","Video output","Wi-Fi router","Rack uplink"]
	var targets:=["پریز مانیتور","ورودی تصویر","پریز کیس","درگاه شبکه","اینترنت"] if fa else ["Display AC","Video input","PC socket","LAN","Internet"]
	var codes:=["AC 01","AC 02","HDMI","WAN","LAN"]
	for x in [0,682]:
		draw_rect(Rect2(x,0,268,420),Color("1b2b42"))
		for dx in [12,256]:
			for y in [12,408]: draw_circle(Vector2(x+dx,y),4,Color("506381"))
	for i in 5:
		if site.cables[i] and site.required(i): cord(left(i),right(Site.LINKS[i]),Color(PALETTE[i]))
	if source>=0: cord(left(source),pointer,Color(PALETTE[source]))
	for i in 5:
		var color:=Color(PALETTE[i]) if site.required(i) else Color("536179")
		for side in 2:
			var j:int=Site.LINKS[i]
			var pos:=left(i) if side==0 else right(j)
			var x:=22 if side==0 else 772
			var hot:=flash>0 and wrong==j and side==1
			var c:=Color("ff506a") if hot else color
			if source==i or pointer.distance_to(pos)<35:
				draw_circle(pos,30+sin(pulse*6)*2,Color(c,.20))
			draw_circle(pos,24,Color(INK))
			draw_circle(pos,20,c,false,3,true)
			if site.cables[i] and site.required(i):
				draw_circle(pos,13,c)
				draw_circle(pos,5,Color.WHITE)
			elif i<2:
				for a in [-5,5]: draw_rect(Rect2(pos+Vector2(a-2,-6),Vector2(4,12)),color)
			else:
				draw_rect(Rect2(pos-Vector2(11,7),Vector2(22,14)),color,false,2)
				for k in 4: draw_rect(Rect2(pos+Vector2(-7+k*4,-3),Vector2(2,6)),color)
			draw_string(FONT,Vector2(x,pos.y-2),inputs[i] if side==0 else targets[j],HORIZONTAL_ALIGNMENT_CENTER,157,18,Color.WHITE if site.required(i) else color)
			draw_string(FONT,Vector2(x,pos.y+20),codes[i] if site.required(i) else ("قفل" if fa else "LOCKED"),HORIZONTAL_ALIGNMENT_CENTER,157,14,c)
