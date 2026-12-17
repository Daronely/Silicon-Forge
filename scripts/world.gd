class_name World
extends Node3D

signal selected(index:int)
const INK := "162339"
const STEEL := "425779"
const ICE := "94afc6"
const MINT := "48ffda"
const AMBER := "ff9954"
const BLUE := "659fff"
var cam := Camera3D.new()
var angle := 0.62
var tilt := 0.57
var pan := Vector3.ZERO
var rig := Node3D.new()
var room := Node3D.new()
var fans: Array[Node3D]=[]
var bars: Array[Node3D]=[]
var pads: Array[Node3D]=[]
var running := false
var live := false
var clock := 0.0
var mats := {}

func box(parent:Node3D,pos:Vector3,size:Vector3,color:String,lit:bool=false,round_shape:bool=false) -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	if round_shape:
		var cylinder := CylinderMesh.new()
		cylinder.top_radius=size.x/2
		cylinder.bottom_radius=size.x/2
		cylinder.height=size.y
		cylinder.radial_segments=32
		obj.mesh=cylinder
	else:
		var cube := BoxMesh.new()
		cube.size=size
		obj.mesh=cube
	var key:=color+str(lit)
	if not mats.has(key):
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(color)
		m.roughness=0.65
		if lit:
			m.emission_enabled=true
			m.emission=Color(color)
			m.emission_energy_multiplier=1.35
		mats[key]=m
	obj.material_override=mats[key]
	parent.add_child(obj)
	obj.position=pos
	return obj

func _ready() -> void:
	add_child(room)
	add_child(rig)
	add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=12.95
	cam.environment=Environment.new()
	cam.environment.background_mode=Environment.BG_COLOR
	cam.environment.background_color=Color("0d1525")
	cam.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	cam.environment.ambient_light_color=Color("b3cafc")
	cam.environment.ambient_light_energy=0.68
	var key:=DirectionalLight3D.new()
	add_child(key)
	key.rotation_degrees=Vector3(-56,-32,0)
	key.shadow_enabled=true
	key.shadow_blur=2
	key.light_energy=1.15
	for i in 2:
		var light:=OmniLight3D.new()
		add_child(light)
		light.position=Vector3(-3+5*i,2.8,-1)
		light.light_color=Color("55bfff" if i==0 else "ff9850")
		light.omni_range=5
		light.light_energy=2
	update_camera()

func update_camera() -> void:
	var dir:=Vector3(sin(angle)*cos(tilt),sin(tilt),cos(angle)*cos(tilt))
	var center:=Vector3(0,1.80,0)+pan+Vector3(cos(angle),0,-sin(angle))*cam.size*0.25
	cam.position=center+dir*22
	cam.look_at(center)

func build_room(level:int,decor:bool) -> void:
	for child in room.get_children(): child.queue_free()
	bars.clear()
	box(room,Vector3(0,-0.25,0),Vector3(9.2,0.44,7.2),INK)
	for x in range(-4,5):
		for z in range(-3,4):
			box(room,Vector3(x,0,z),Vector3(.98,.09,.98),"344865" if (x+z)%2 else "394e6b")
	for i in 9:
		box(room,Vector3(i-4,1.92,-3.5),Vector3(.984,3.84,.16),"314563")
	for i in 7:
		box(room,Vector3(-4.5,1.92,i-3),Vector3(.16,3.84,.984),"273951")
	for y in [.18,3.82]:
		box(room,Vector3(-4.42,y,0),Vector3(.24,.16,7.15),INK)
		box(room,Vector3(0,y,-3.46),Vector3(9.15,.16,.24),INK)
	box(room,Vector3(-4.28,3.64,0),Vector3(.06,.045,6.7),BLUE,true)
	box(room,Vector3(0,3.64,-3.31),Vector3(8.7,.045,.06),MINT,true)
	# A city skyline behind the window
	box(room,Vector3(-.4,2.4,-3.36),Vector3(4.95,1.98,.16),INK)
	box(room,Vector3(-.4,2.4,-3.26),Vector3(4.72,1.75,.04),"4056a9",true)
	for i in 19:
		var h:=.21+fmod(i*.73,1.05)
		var x:=-2.64+i*.248
		box(room,Vector3(x,1.53+h/2,-3.21),Vector3(.24,h,.04),"263768")
		for j in int(h*6):
			box(room,Vector3(x,1.61+j*.15,-3.18),Vector3(.08,.04,.02),AMBER if (i+j)%3==0 else BLUE,true)
	for x in [-1.56,.76]:
		box(room,Vector3(x,2.4,-3.13),Vector3(.08,1.82,.14),INK)
	# Storage and instrument rack
	for i in 3:
		var z:=-2.25+i*1.38
		box(room,Vector3(-3.88,.69,z),Vector3(1,1.26,1.32),INK)
		for j in 3:
			box(room,Vector3(-3.35,.29+j*.39,z),Vector3(.09,.34,1.21),STEEL)
			box(room,Vector3(-3.29,.35+j*.39,z),Vector3(.04,.045,.43),ICE)
	for y in [1.36,2.62]:
		box(room,Vector3(-3.95,y,-.9),Vector3(1.2,.12,4.15),"b57851")
		for i in 7:
			var h:=.26+.09*(i%4)
			box(room,Vector3(-3.96,y+.06+h/2,-2.55+i*.53),Vector3(.66,h,.46),[ICE,INK,AMBER,STEEL][i%4])
			box(room,Vector3(-3.62,y+.19,-2.55+i*.53),Vector3(.03,.06,.22),INK)
	for i in range(1+level):
		var x:=3.43
		var z:=-2.6+i*1.46
		box(room,Vector3(x,1.41,z),Vector3(1.32,2.72,1.24),INK)
		for j in 8:
			box(room,Vector3(x,.36+j*.30,z+.64),Vector3(1.15,.25,.1),STEEL)
			box(room,Vector3(x-.33,.36+j*.30,z+.71),Vector3(.26,.035,.04),MINT if j%3 else AMBER,true)
			for k in 6: box(room,Vector3(x+.08+k*.07,.36+j*.30,z+.7),Vector3(.026,.15,.03),INK)
	if level:
		box(room,Vector3(4.94,.02,-.9),Vector3(.9,.08,5.24),STEEL)
		box(room,Vector3(5.36,.14,-.9),Vector3(.05,.06,5.24),MINT,true)
	if decor:
		for x in [-3.62,3.54]:
			box(room,Vector3(x,.43,2.42),Vector3(.8,.76,.8),ICE,false,true)
			for i in 11:
				var leaf:=box(room,Vector3(x+sin(i*2.4)*.32,1.16,2.42+cos(i*2.4)*.32),Vector3(.18,.8+i*.045,.22),"32b995" if i%2 else "70dbac")
				leaf.rotation=Vector3(cos(i*2.4)*.48,0,-sin(i*2.4)*.48)
	# Main workbench
	for x in [-2.24,2.24]:
		for z in [-1.43,1.68]:
			box(room,Vector3(x,.68,z),Vector3(.26,1.36,.28),INK)
			box(room,Vector3(x,.22,z),Vector3(.32,.22,.34),AMBER)
	box(room,Vector3(0,1.31,.12),Vector3(5.18,.3,3.78),INK)
	box(room,Vector3(0,1.51,.12),Vector3(5.26,.16,3.86),"cf9063")
	box(room,Vector3(0,1.33,2.02),Vector3(3.88,.04,.045),MINT,true)
	box(room,Vector3(0,1.61,.44),Vector3(4.81,.05,2.68),INK)
	box(room,Vector3(0,2,-1.52),Vector3(.22,1,.18),STEEL)
	box(room,Vector3(0,2.59,-1.46),Vector3(3.48,1.48,.18),INK)
	box(room,Vector3(0,2.59,-1.35),Vector3(3.26,1.26,.06),"0a2134")
	for i in 26:
		var bar:=box(room,Vector3(-1.48+i*.118,2.15,-1.30),Vector3(.073,1,.035),MINT if i<19 else AMBER,true)
		bars.append(bar)
	for x in [-2.12,2.12]:
		box(room,Vector3(x,1.96,-1.34),Vector3(.49,.74,.49),STEEL)
		box(room,Vector3(x,2,-1.07),Vector3(.34,.07,.34),INK,false,true).rotation.x=PI/2
		box(room,Vector3(x,2,-1.02),Vector3(.12,.05,.12),AMBER,true,true).rotation.x=PI/2

func assemble(b:Business,focus:int) -> void:
	for child in rig.get_children(): child.queue_free()
	pads.clear()
	fans.clear()
	live=b.connected
	for i in 6:
		var pos:=Vector3((i%3-1)*1.55,1.67,-.19 if i<3 else 1.08)
		var installed:bool=b.slots[i]>=0
		var accent:String=AMBER if b.slots[i]>0 else MINT
		var pad:=box(rig,pos,Vector3(1.44,.06,1.15),accent if i==focus or installed else STEEL,true)
		pads.append(pad)
		box(pad,Vector3(0,.04,0),Vector3(1.36,.05,1.07),"183952" if installed else INK)
		if not installed:
			var label:=Label3D.new()
			pad.add_child(label)
			label.position.y=.08
			label.position.y=.15
			label.pixel_size=.006
			label.font_size=38
			label.outline_size=3
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.text="+ "+Hardware.SLOTS[i]
			label.modulate=Color(MINT if i==focus else "eff6ff")
			continue
		match i:
			0,1:
				box(pad,Vector3(0,.11,0),Vector3(.68,.1,.68),ICE)
				box(pad,Vector3(0,.18,0),Vector3(.53,.06,.53),INK if i==0 else AMBER)
				for j in 8:
					for side in [-1,1]:
						box(pad,Vector3(side*.46,.10,-.36+j*.1),Vector3(.15,.05,.04),"ffbf68")
			2,5:
				box(pad,Vector3(0,.19,0),Vector3(1.26,.26,.94),STEEL)
				for j in (2 if i==2 else 1):
					var d:=.56 if i==2 else .88
					var fan:=box(pad,Vector3(-.31+j*.62 if i==2 else 0, .34,0),Vector3(d,.06,d),INK,false,true)
					fans.append(fan)
					for k in 4:
						box(fan,Vector3(0,.04,0),Vector3(d*.83,.026,.065),ICE).rotation.y=k*PI/4
					box(fan,Vector3(0,.07,0),Vector3(.16,.04,.16),accent,true,true)
			3:
				for j in 3:
					box(pad,Vector3(0,.23,-.32+j*.32),Vector3(1.15,.32,.11),STEEL)
					box(pad,Vector3(0,.4,-.32+j*.32),Vector3(1.12,.04,.09),accent,true)
			4:
				box(pad,Vector3(0,.31,0),Vector3(1.12,.49,.88),STEEL)
				for j in 9: box(pad,Vector3(-.4+j*.1,.56,0),Vector3(.048,.02,.64),INK)
				box(pad,Vector3(.25,.29,.45),Vector3(.27,.08,.03),MINT if live else AMBER,true)
	if live:
		for x in [-.22,.22]:
			box(rig,Vector3(x,1.73,1.82),Vector3(.07,.08,.51),BLUE if x<0 else AMBER,true)

func _process(delta:float) -> void:
	clock+=delta
	if live:
		for fan in fans: fan.rotate_y(delta*(14 if running else 3))
	for i in bars.size():
		var h:=.12+(.82 if running else .37)*absf(sin(i*.35+clock)*cos(i*.65-clock*.7))
		bars[i].scale.y=h
		bars[i].position.y=2.09+h/2

func _unhandled_input(e:InputEvent) -> void:
	if e is InputEventMouseMotion:
		if e.button_mask & MOUSE_BUTTON_MASK_RIGHT:
			angle-=e.relative.x*.008
			tilt=clampf(tilt+e.relative.y*.007,.26,1.4)
		elif e.button_mask & MOUSE_BUTTON_MASK_MIDDLE:
			pan=(pan+(-cam.basis.x*e.relative.x+cam.basis.y*e.relative.y)*cam.size/800).limit_length(5)
		else: return
	elif e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: cam.size=maxf(4,cam.size-.7)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: cam.size=minf(17,cam.size+.7)
		if e.button_index==MOUSE_BUTTON_LEFT:
			var hit:Variant=Plane(Vector3.UP,1.8).intersects_ray(cam.project_ray_origin(e.position),cam.project_ray_normal(e.position))
			if hit!=null:
				for i in pads.size():
					var diff:Vector3=hit-pads[i].position
					if absf(diff.x)<.75 and absf(diff.z)<.64: selected.emit(i)
	elif e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_R:
				angle=.62
				tilt=.57
				pan=Vector3.ZERO
				cam.size=12.95
			KEY_Q: angle-=.12
			KEY_E: angle+=.12
			_: return
	update_camera()
