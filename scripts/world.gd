class_name World
extends Node3D

var rack_count:=1
var site:=Site.new()
var shift:=Vector3.ZERO
var building:Array[Node3D]=[]
var room_level:=0
signal picked(item:int)
signal placed(item:int,spot:int)
var packages:Dictionary={}
var hand:=Node3D.new()
var carried:=-1
var hovering:=-1
var markers:Array[Node3D]=[]
var parcel:=Node3D.new()
var outline:=Node3D.new()
var die_count:=0
signal station(target:String)
var stage:="title"
var base:=Vector3.ZERO
var offset:=0.0
var closed:=Node3D.new()
var chip:=Node3D.new()
var key_light:DirectionalLight3D
var persian:=false
var tower_fans:Array[Node3D]=[]
var accent_lamp:=OmniLight3D.new()
var current_spec:=[]
var travel:Tween
var picking:=false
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
	add_child(closed)
	add_child(chip)
	add_child(accent_lamp)
	accent_lamp.position=Vector3(.4,3.5,1)
	accent_lamp.omni_range=5
	accent_lamp.light_energy=1.5
	add_child(room)
	add_child(hand)
	hand.add_child(parcel)
	hand.add_child(outline)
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
	key_light=key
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
	var center:=base+pan+Vector3(cos(angle),0,-sin(angle))*cam.size*offset
	cam.position=center+dir*22
	cam.look_at(center)

func build_room(level:int,decor:bool,theme:int=0,servers:int=0) -> void:
	for child in room.get_children():
		room.remove_child(child)
		child.queue_free()
	bars.clear()
	rack_count=site.racks()
	room_level=level
	shift=site.bench_offset()
	packages.clear()
	closed.position=shift
	closed.scale.x=1 if site.spots[1]==1 else -1
	rig.position=shift
	building.clear()
	var accent:String=[MINT,"ff8952","b084ff"][theme]
	accent_lamp.light_color=Color(accent)
	desk(accent if site.powered else STEEL)
	for j in servers:
		box(room,Vector3(4.85+floori(j/2.0)*1.68,.36+(j%2)*.6,site.anchor(5 if j<2 else 8).z+.74),Vector3(.98,.18,.05),accent,true)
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
	box(room,Vector3(0,3.64,-3.31),Vector3(8.7,.045,.06),accent,true)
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
	if level>0:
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
	for i in rack_count:
		var x:=4.85+i*1.68
		var z:=site.anchor(5 if i==0 else 8).z
		box(room,Vector3(x,1.41,z),Vector3(1.32,2.72,1.24),INK)
		for j in 8:
			box(room,Vector3(x,.36+j*.30,z+.64),Vector3(1.15,.25,.1),STEEL)
			box(room,Vector3(x-.33,.36+j*.30,z+.71),Vector3(.26,.035,.04),MINT if j%3 else AMBER,true)
			for k in 6: box(room,Vector3(x+.08+k*.07,.36+j*.30,z+.7),Vector3(.026,.15,.03),INK)
	for i in level:
		var x:=5.42+i*1.84
		box(room,Vector3(x,-.25,0),Vector3(1.84,.44,7.2),INK)
		box(room,Vector3(x,1.92,-3.5),Vector3(1.83,3.84,.16),"314563")
		box(room,Vector3(x,3.64,-3.31),Vector3(1.83,.045,.06),accent,true)
		for z in range(-3,4): box(room,Vector3(x,0,z),Vector3(1.82,.09,.98),STEEL)
	if site.ready(3):
		var wx:=site.anchor(3).x
		box(room,Vector3(wx,2.44,-3.04),Vector3(1.16,.4,.48),INK)
		for x in [wx-.4,wx+.4]:
			box(room,Vector3(x,2.97,-3.09),Vector3(.055,.81,.055),ICE)
		for j in 5: box(room,Vector3(wx-.32+j*.16,2.45,-2.78),Vector3(.065,.06,.03),MINT if site.network() else AMBER,true)
	for i in 9:
		if site.state[i]==Site.BOXED:
			var loc:=Vector3(-3.64+packages.size()*1.34,.44,2.81)
			if site.position==2 and site.state[0]>=Site.BUILDING: loc.z=-2.55
			packages[i]=loc
			var crate:=Node3D.new()
			room.add_child(crate)
			crate.position=loc
			crate.name="Crate%d"%i
			carton(crate,i)
		if site.state[i]==Site.BUILDING:
			var pos:=site.anchor(i)
			var d:=4.85 if i==0 else 1.12
			var scaffold:=box(room,pos+Vector3.UP*.19,Vector3(d,.22,1),STEEL)
			for k in 5: box(scaffold,Vector3((k-2)*d*.19,.12,0),Vector3(d*.09,.05,.98),AMBER,true)
			building.append(box(room,pos+Vector3.UP*.45,Vector3(d,.05,1),MINT,true))
	if site.linked():
		# Network trunk follows the back wall down to the first rack.
		var x0:=site.anchor(3).x
		box(room,Vector3((4.85+x0)*.5,2.32,-3.09),Vector3(4.85-x0,.043,.043),BLUE,true)
		var length:=site.anchor(5).z+3.09
		box(room,Vector3(4.85,2.32,-3.09+length*.5),Vector3(.043,.043,length),BLUE,true)
	if not site.ready(0): return
	var bench:=Node3D.new()
	room.add_child(bench)
	bench.position=shift
	if decor:
		for x in [-3.62,3.54]:
			box(room,Vector3(x,.43,2.42),Vector3(.8,.76,.8),ICE,false,true)
			for i in 11:
				var leaf:=box(room,Vector3(x+sin(i*2.4)*.32,1.16,2.42+cos(i*2.4)*.32),Vector3(.18,.8+i*.045,.22),"32b995" if i%2 else "70dbac")
				leaf.rotation=Vector3(cos(i*2.4)*.48,0,-sin(i*2.4)*.48)
	# Main workbench
	for x in [-2.24,2.24]:
		for z in [-1.43,1.68]:
			box(bench,Vector3(x,.68,z),Vector3(.26,1.36,.28),INK)
			box(bench,Vector3(x,.22,z),Vector3(.32,.22,.34),AMBER)
	box(bench,Vector3(0,1.31,.12),Vector3(5.18,.3,3.78),INK)
	box(bench,Vector3(0,1.51,.12),Vector3(5.26,.16,3.86),"cf9063")
	box(bench,Vector3(0,1.33,2.02),Vector3(3.88,.04,.045),accent,true)
	box(bench,Vector3(0,1.61,.44),Vector3(4.81,.05,2.68),INK)
	if not site.ready(2): return
	if site.cables[2]:
		var sign_x:=1 if site.spots[1]==1 else -1
		box(bench,Vector3(.68*sign_x,1.72,-1.19),Vector3(1.32,.06,.06),MINT,true)
		box(bench,Vector3(1.33*sign_x,1.72,-.77),Vector3(.06,.06,.91),MINT,true)
	if site.ready(6):
		var dock:=site.anchor(6)-shift
		box(bench,dock+Vector3.UP*.085,Vector3(1.12,.17,.39),STEEL)
		for i in 5: box(bench,dock+Vector3(-.30+i*.15,.1,.2),Vector3(.07,.04,.05),MINT,true)
	var display:=Node3D.new()
	bench.add_child(display)
	display.position.x=site.anchor(2).x-shift.x
	box(display,Vector3(0,2,-1.52),Vector3(.22,1,.18),STEEL)
	box(display,Vector3(0,2.59,-1.46),Vector3(3.48,1.48,.18),INK)
	box(display,Vector3(0,2.59,-1.35),Vector3(3.26,1.26,.06),"0a2134")
	if site.powered and not site.gui():
		var prompt:=Label3D.new()
		display.add_child(prompt)
		prompt.text="forge@home:~$ _"
		prompt.position=Vector3(-.36,2.88,-1.28)
		prompt.font_size=38
		prompt.pixel_size=.006
		prompt.outline_size=0
	for i in (26 if site.powered and site.gui() else 0):
		var bar:=box(display,Vector3(-1.48+i*.118,2.15,-1.30),Vector3(.073,1,.035),MINT if i<19 else AMBER,true)
		bars.append(bar)
	for x in ([-2.12,2.12] if site.spots[2]==1 else []):
		box(bench,Vector3(x,1.96,-1.34),Vector3(.49,.74,.49),STEEL)
		box(bench,Vector3(x,2,-1.07),Vector3(.34,.07,.34),INK,false,true).rotation.x=PI/2
		box(bench,Vector3(x,2,-1.02),Vector3(.12,.05,.12),AMBER,true,true).rotation.x=PI/2

func assemble(b:Business,focus:int) -> void:
	for child in rig.get_children(): child.queue_free()
	pads.clear()
	fans.clear()
	live=b.connected
	for side in [-1,1]:
		box(rig,Vector3(side*2.43,1.71,.44),Vector3(.115,.24,2.96),STEEL)
		box(rig,Vector3(0,1.71,.44+side*1.43),Vector3(4.82,.24,.13),STEEL)
		for j in 28: box(rig,Vector3(side*2.43,1.836,-.8+j*.091),Vector3(.078,.012,.049),INK)
		for x in [-2.42,2.42]: box(rig,Vector3(x,1.847,.44+side*1.42),Vector3(.105,.03,.105),ICE,false,true)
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
			label.text=(["برد","پردازنده","گرافیک","رم","برق","خنک‌کننده"][i] if persian else Hardware.SLOTS[i])
			label.font=preload("res://assets/Vazirmatn.ttf")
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
	if carried>=0 and stage=="place": follow(get_viewport().get_mouse_position())
	if stage=="title":
		angle=.58+.09*sin(clock*.19)
		update_camera()
	if chip.visible:
		chip.rotation.y=.32*sin(clock*.55)
		chip.position.y=2.6+.055*sin(clock*2)
	for beam in building: beam.position.y+=cos(clock*4)*delta*.87
	if site.powered:
		for rotor in tower_fans: rotor.rotate_y(delta*(8.0 if running else 1.6))
	if live:
		for fan in fans: fan.rotate_y(delta*(14 if running else 3))
	for i in bars.size():
		var h:=.12+(.82 if running else .37)*absf(sin(i*.35+clock)*cos(i*.65-clock*.7))
		bars[i].scale.y=h
		bars[i].position.y=2.09+h/2

func _unhandled_input(e:InputEvent) -> void:
	if not picking: return
	if stage=="place":
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			follow(e.position)
			if hovering>=0: placed.emit(carried,hovering)
		return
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
			if stage=="home":
				var item:=package_at(e.position)
				if item>=0:
					picked.emit(item)
					return
				var target:=point_at(e.position)
				if target: station.emit(target)
				return
			if stage!="open": return
			var hit:Variant=Plane(Vector3.UP,1.8).intersects_ray(cam.project_ray_origin(e.position),cam.project_ray_normal(e.position))
			if hit!=null:
				for i in pads.size():
					var diff:Vector3=hit-pads[i].global_position
					if absf(diff.x)<.75 and absf(diff.z)<.64: selected.emit(i)
	elif e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_R:
				frame(stage,true)
			KEY_Q: angle-=.12
			KEY_E: angle+=.12
			_: return
	update_camera()

func frame(target:String,reset:bool=false) -> void:
	if stage==target and not reset: return
	stage=target
	hand.visible=stage=="place"
	room.visible=stage!="chip"
	closed.visible=stage not in ["chip","open"]
	rig.visible=stage=="open"
	chip.visible=stage=="chip"
	cam.environment.background_color=Color("0a1120" if chip.visible else "0c172a")
	var old_size:=cam.size
	pan=Vector3.ZERO
	# Size, yaw, elevation, horizontal composition and subject.
	var views:={
		"place":[10.8,.24,.95,0,Vector3(.12,1,0)],
		"title":[9.6,.58,.52,-.29,Vector3(0,1.72,0)],
		"home":[10.45+room_level*.87,.54,.55,0,Vector3(room_level*.84,1.72,0)],
		"wire":[5.9,-.25,.42,0,Vector3(0,1.8,0)+shift],
		"terminal":[4.5,0,.04,0,Vector3(0,2.59,-1.4)+shift],
		"desk":[8.7,.58,.55,.30,Vector3(0,1.82,0)],
		"open":[6.28,.12,1.02,.31,Vector3(0,1.67,.28)+shift],
		"chip":[10.6,.49,.68,.30,Vector3(0,2.6,0)]}
	if stage=="place":
		if carried in [1,2,6]: views.place=[6.9,.12,1.09,0,Vector3(0,1.9,.05)+shift]
		if carried==3: views.place=[5.8,0,.15,0,Vector3(3.42,2.44,-3)]
		if carried in [5,8]: views.place=[10,.24,.91,0,Vector3(site.anchor(carried).x,1,0)]
	var v:Array=views[stage]
	angle=v[1]
	tilt=v[2]
	offset=v[3]
	base=v[4]
	if travel: travel.kill()
	cam.size=v[0]
	update_camera()
	if is_inside_tree() and DisplayServer.get_name()!="headless":
		travel=create_tween()
		travel.tween_method(zoom_frame,lerpf(cam.size,old_size,.85 if stage in ["wire","terminal"] else .13),cam.size,.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func zoom_frame(value:float) -> void:
	cam.size=value
	update_camera()

func desk(accent:String) -> void:
	for c in closed.get_children(): c.queue_free()
	tower_fans.clear()
	if not site.ready(1): return
	# Keyboard, desk mat, mouse and ceramic mug.
	box(closed,Vector3(-.6,1.665,.5),Vector3(3.18,.045,1.75),"263657")
	box(closed,Vector3(-.9,1.735,.48),Vector3(1.98,.10,.77),INK)
	for i in 14:
		for j in 5:
			var col:=accent if i==0 or (j==4 and i in [5,6,7,8]) else ICE
			box(closed,Vector3(-1.79+i*.137,1.814,.20+j*.14),Vector3(.117,.052,.114),col)
	box(closed,Vector3(.63,1.77,.51),Vector3(.33,.18,.49),ICE)
	box(closed,Vector3(.63,1.87,.42),Vector3(.045,.035,.15),accent,true)
	box(closed,Vector3(-1.94,1.87,-.54),Vector3(.41,.47,.41),AMBER,false,true)
	box(closed,Vector3(-1.94,2.11,-.54),Vector3(.35,.015,.35),"422739",false,true)
	box(closed,Vector3(-2.16,1.89,-.54),Vector3(.2,.19,.09),AMBER)
	# Dual intake tower
	box(closed,Vector3(1.82,2.54,.41),Vector3(1.21,1.80,1.64),ICE if site.ready(6) else "344869")
	box(closed,Vector3(1.82,2.54,1.26),Vector3(1.15,1.76,.10),INK)
	box(closed,Vector3(2.45,2.54,.41),Vector3(.05,1.6,1.45),"101c33")
	for i in 9:
		box(closed,Vector3(2.49,2.44,i*.14-.15),Vector3(.035,.76,.047),STEEL)
	box(closed,Vector3(2.5,3.15,.4),Vector3(.04,.04,1.30),accent,true)
	for i in 2:
		var f:=box(closed,Vector3(1.82,2.12+i*.79,1.34),Vector3(.73,.04,.73),accent,true,true)
		f.rotation.x=PI/2
		var rotor:=box(f,Vector3(0,.045,0),Vector3(.65,.04,.65),INK,false,true)
		tower_fans.append(rotor)
		for j in 4:
			box(rotor,Vector3(0,.045,0),Vector3(.54,.02,.065),STEEL).rotation.y=j*PI/4
		box(rotor,Vector3(0,.07,0),Vector3(.15,.025,.15),accent,true,true)
	for i in 8:
		box(closed,Vector3(1.82,3.455,-.19+i*.13),Vector3(.86,.02,.06),INK)

func silicon(spec:Array) -> void:
	if current_spec==spec: return
	current_spec=spec.duplicate()
	for c in chip.get_children():
		chip.remove_child(c)
		c.queue_free()
	var tone:String=[AMBER,MINT,"c49bff"][spec[2]]
	for i in 3:
		var d:=6.35-i*.44
		box(chip,Vector3(0,-.56+i*.14,0),Vector3(d,.11,d),[INK,tone,"145464"][i],i==1)
	for i in 21:
		for side in [-1,1]:
			var x:float=(i-10)*.255
			box(chip,Vector3(x,-.25,side*2.96),Vector3(.13,.18,.48),"e4a54b")
			box(chip,Vector3(side*2.96,-.25,x),Vector3(.48,.18,.13),"e4a54b")
	for i in 4:
		for j in 18:
			var a:=i*PI/2
			var p:=Vector3(-2.14+j*.249,-.17,2.46).rotated(Vector3.UP,a)
			box(chip,p,Vector3(.09,.035,.58),tone if j%4==0 else "53a9a4",j%4==0).rotation.y=a
	box(chip,Vector3.ZERO,Vector3(4.44,.38,4.44),ICE if spec[3]==0 else "e4a54b")
	box(chip,Vector3(0,.21,0),Vector3(4.18,.08,4.18),INK)
	die_count=(int(spec[0])+1)*4
	var cols:=2 if die_count==4 else 4
	var rows:=floori(float(die_count)/cols)
	var w:=4.0/cols
	var h:=4.0/rows
	for i in die_count:
		var x:float=(i%cols+.5)*w-2
		var z:float=(floori(float(i)/cols)+.5)*h-2
		var tile:=box(chip,Vector3(x,.29,z),Vector3(w-.07,.09,h-.07),tone,true)
		tile.name="Core%d"%i
		box(chip,Vector3(x,.355,z),Vector3(w-.15,.065,h-.15),"164756")
		var traces:int=3+spec[1]*2
		for j in traces:
			box(chip,Vector3(x+(float(j)/(traces-1)-.5)*(w-.36),.40,z-h*.07),Vector3(w*.052,.02,h*.49),tone,true)
		box(chip,Vector3(x,.40,z+h*.29),Vector3(w*.60,.02,.055),ICE)

func point_at(point:Vector2) -> String:
	var origin:=cam.project_ray_origin(point)
	var dir:=cam.project_ray_normal(point)
	var targets:={
		"rig":AABB(site.anchor(1)-Vector3(.64,.06,.85),Vector3(1.28,1.97,1.77)),
		"brief":AABB(site.anchor(2)+Vector3(-1.77,.18,-.12),Vector3(3.54,1.58,.34)),
		"lab":AABB(Vector3(4.14,0,-3.3),Vector3(1.68*rack_count,2.88,1.46))}
	if not site.ready(1): targets.erase("rig")
	if not site.ready(2): targets.erase("brief")
	targets.erase("lab")
	for i in rack_count:
		var rack:=site.anchor(5 if i==0 else 8)
		if AABB(rack-Vector3(.68,0,.67),Vector3(1.36,2.88,1.36)).intersects_ray(origin,dir)!=null: return "lab"
	if site.ready(3): targets["wire"]=AABB(site.anchor(3)-Vector3(.60,.22,.28),Vector3(1.2,1.2,.64))
	var closest:=INF
	var found:=""
	for key in targets:
		var contact:Variant=targets[key].intersects_ray(origin,dir)
		if contact!=null and origin.distance_to(contact)<closest:
			found=key
			closest=origin.distance_to(contact)
	return found

func carton(parent:Node3D,i:int) -> void:
	box(parent,Vector3.ZERO,Vector3(1,.78,.78),"be7c46")
	box(parent,Vector3.ZERO,Vector3(.17,.80,.80),"ffce79")
	box(parent,Vector3(.26,0,.40),Vector3(.25,.18,.03),ICE)
	box(parent,Vector3(0,-.37,0),Vector3(1.04,.045,.83),MINT,true)
	var tag:=Label3D.new()
	parent.add_child(tag)
	tag.text=(["میز","کیس","مانیتور","مودم","","رک ۱","ارتقا","","رک ۲"] if persian else ["Desk","PC","Screen","Wi-Fi","","Rack A","Pro","","Rack B"])[i]
	tag.font=preload("res://assets/Vazirmatn.ttf")
	tag.position.y=.71
	tag.pixel_size=.006
	tag.font_size=43
	tag.outline_size=12
	tag.no_depth_test=true
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED

func package_at(point:Vector2) -> int:
	for i in packages:
		var loc:Vector3=packages[i]
		if AABB(loc-Vector3(.54,.4,.43),Vector3(1.08,1.42,.86)).intersects_ray(cam.project_ray_origin(point),cam.project_ray_normal(point))!=null:
			return i
	return -1

func taking(item:int) -> void:
	for i in packages:
		var crate:=room.get_node_or_null("Crate%d"%i)
		if crate: crate.visible=i!=item
	if item==carried: return
	carried=item
	hovering=-1
	for marker in markers: marker.queue_free()
	markers.clear()
	for child in parcel.get_children(): child.queue_free()
	for child in outline.get_children(): child.queue_free()
	outline.visible=false
	if item<0: return
	carton(parcel,item)
	var half:Vector2=[Vector2(2.62,1.91),Vector2(.61,.84),Vector2(1.74,.18),Vector2(.57,.23),Vector2.ONE,Vector2(.67,.62),Vector2(.55,.2),Vector2.ONE,Vector2(.67,.62)][item]
	for side in [-1,1]:
		box(outline,Vector3(0,0,side*half.y),Vector3(2*half.x,.06,.045),MINT,true)
		box(outline,Vector3(side*half.x,0,0),Vector3(.045,.06,2*half.y),MINT,true)
	parcel.scale=Vector3.ONE*(.5 if item in [1,2,3,6] else .8)
	for i in Site.COUNTS[item]:
		var marker:=Node3D.new()
		hand.add_child(marker)
		marker.position=site.anchor(item,i)+Vector3.UP*.12
		markers.append(marker)
		var plate:=box(marker,Vector3.ZERO,Vector3(.42,.42,.42),MINT,true,true)
		plate.scale.y=.1
		plate.rotation.x=PI/2 if item==3 else 0.
		var number:=Label3D.new()
		marker.add_child(number)
		number.position.y=.04
		number.text=str(i+1)
		number.font_size=40
		number.pixel_size=.005
		number.modulate=Color(INK)
		number.outline_size=0
		number.no_depth_test=true
		number.billboard=BaseMaterial3D.BILLBOARD_ENABLED

func follow(mouse:Vector2) -> void:
	var closest:=45.0
	hovering=-1
	for i in markers.size():
		var d:=cam.unproject_position(markers[i].global_position).distance_to(mouse)
		if d<closest:
			closest=d
			hovering=i
	for i in markers.size(): markers[i].scale=Vector3.ONE*(1.3 if hovering==i else 1.)
	outline.visible=hovering>=0
	if hovering>=0: outline.position=site.anchor(carried,hovering)+Vector3.UP*.08
	parcel.position=cam.project_position(mouse+Vector2(20,-48),16)
	parcel.rotation.y=.18*sin(clock*2)
