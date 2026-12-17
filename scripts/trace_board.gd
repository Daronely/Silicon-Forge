class_name TraceBoard
extends Control

signal solved
var points:Array[Vector2]=[]
var progress:=0
var cursor:=Vector2.ZERO
var dragging:=false
var miss:=0.0

func _ready() -> void:
	custom_minimum_size=Vector2(380,225)
	mouse_default_cursor_shape=Control.CURSOR_CROSS
	var lanes:=[0,1,2,3]
	for i in 3:
		lanes.shuffle()
		for k in 2:
			points.append(Vector2(50+i*142,32+lanes[k]*52))

func _process(delta:float) -> void:
	if miss>0:
		miss-=delta
		queue_redraw()

func _gui_input(event:InputEvent) -> void:
	if progress>=points.size(): return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		dragging=event.pressed
		if dragging: visit(event.position)
	elif event is InputEventMouseMotion and dragging:
		visit(event.position)
	accept_event()

func visit(pos:Vector2) -> void:
	cursor=pos
	for i in points.size():
		if points[i].distance_to(pos)>21 or i<progress: continue
		if i!=progress:
			progress=0
			miss=.45
			dragging=false
		else:
			progress+=1
			if progress==points.size(): solved.emit()
		break
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("371d26" if miss>0 else "071925"))
	for x in range(12,int(size.x),16):
		for y in range(12,int(size.y),16): draw_circle(Vector2(x,y),1,Color("234157"))
	for i in range(1,progress):
		draw_line(points[i-1],points[i],Color("53ecc8"),5,true)
	if dragging and progress and progress<points.size():
		draw_line(points[progress-1],cursor,Color("fee394"),2,true)
	for i in points.size():
		var c:=Color("54eaca" if i<progress else ("ffd17f" if i==progress else "527994"))
		draw_circle(points[i],21,c)
		draw_circle(points[i],18,Color("102336"))
		draw_string(ThemeDB.fallback_font,points[i]+Vector2(-6,7),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,20,c)
