extends Node3D

const GREEN := "57e9c4"
const FADE := "a0b4ce"
const WHITE := "eff6ff"
const GOLD := "ffb477"
var b := Business.new()
var save_path := Save.PATH
var world := World.new()
var hud := CanvasLayer.new()
var page := 0
var slot := 0
var speed := 1
var notice := ""
var meter:ProgressBar
var timer:Label
var last_save := 0.0
var sound:=AudioStreamPlayer.new()

func _ready() -> void:
	Save.read_into(b,save_path)
	add_child(world)
	add_child(hud)
	add_child(sound)
	world.build_room(b.lab,b.decor)
	world.selected.connect(pick)
	if b.active: page=2 if b.connected else 1
	slot=maxi(0,b.slots.find(-1))
	refresh()

func beep(freq:float) -> void:
	if DisplayServer.get_name()=="headless": return
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate=22050
	var data:=PackedByteArray()
	for i in 2400: data.append(int(30*sin(TAU*freq*i/22050.0)*(1-i/2400.0)) & 255)
	wav.data=data
	sound.stream=wav
	sound.play()

func style(color:String,radius:int=9) -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=Color(color)
	s.set_corner_radius_all(radius)
	return s

func panel(x:int,y:int,w:int,h:int) -> VBoxContainer:
	var p:=Panel.new()
	hud.add_child(p)
	p.position=Vector2(x,y)
	p.size=Vector2(w,h)
	p.add_theme_stylebox_override("panel",style("162339",16))
	var v:=VBoxContainer.new()
	p.add_child(v)
	v.position=Vector2(20,16)
	v.size=Vector2(w-40,h-32)
	v.add_theme_constant_override("separation",10)
	return v

func row(parent:Control) -> HBoxContainer:
	var h:=HBoxContainer.new()
	parent.add_child(h)
	h.add_theme_constant_override("separation",7)
	return h

func label(parent:Control,msg:String,px:int=16,color:String=WHITE) -> Label:
	var l:=Label.new()
	l.text=msg
	l.add_theme_font_size_override("font_size",px)
	l.add_theme_color_override("font_color",Color(color))
	l.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	parent.add_child(l)
	return l

func button(parent:Control,msg:String,action:Callable,primary:bool=false,tip:String="") -> Button:
	var btn:=Button.new()
	btn.text=msg
	btn.tooltip_text=tip
	btn.custom_minimum_size.y=41
	btn.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size",15)
	btn.add_theme_stylebox_override("normal",style(GREEN if primary else "263954"))
	btn.add_theme_stylebox_override("hover",style("91ffe0" if primary else "365273"))
	btn.add_theme_stylebox_override("pressed",style("3ab8a2"))
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		btn.add_theme_color_override(state,Color("102238" if primary else WHITE))
	parent.add_child(btn)
	btn.pressed.connect(func()->void:
		notice=""
		action.call()
		beep(640 if notice.is_empty() else 250)
		refresh())
	return btn

func pick(i:int) -> void:
	slot=i
	page=1
	notice=""
	refresh()

func refresh() -> void:
	for c in hud.get_children():
		hud.remove_child(c)
		c.queue_free()
	meter=null
	world.assemble(b,slot if page==1 else -1)
	world.running=b.remaining>0
	var bar:=row(panel(22,20,1236,78))
	var icon:=TextureRect.new()
	icon.texture=preload("res://assets/forge.svg")
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.custom_minimum_size.x=46
	bar.add_child(icon)
	label(bar," SILICON FORGE",24)
	label(bar,"HOME LAB   /   0%d"%(b.lab+1),15,FADE)
	label(bar,"%02d   DELIVERED"%b.sales,15,FADE)
	label(bar,"$ %d"%b.cash,23,GREEN)
	button(bar,"Save",func()->void:notice="Saved locally." if Save.write(b,save_path) else "Save failed.")
	var v:=panel(857,116,401,662)
	var nav:=row(v)
	for i in 4:
		button(nav,["Brief","Rig","Train","Lab"][i],func()->void:page=i,page==i,"Shortcut %d"%(i+1))
	v.add_child(HSeparator.new())
	match page:
		0: brief(v)
		1: hardware(v)
		2: train(v)
		3: lab(v)
	var foot:=panel(22,682,814,96)
	label(foot,notice if notice else Tutorial.hint(b),18,GOLD if notice else GREEN)
	label(foot,"Right drag   Orbit      /      Wheel   Zoom      /      Middle drag   Pan      /      R   Reset      /      1–4   Tabs",14,FADE)
	if not Save.write(b,save_path): label(foot,"Save failed",14,GOLD)

func metric(v:Control,key:String,value:String,color:String=WHITE) -> void:
	var h:=row(v)
	label(h,key,16,FADE)
	label(h,value,17,color).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT

func brief(v:Control) -> void:
	var j:=b.job()
	label(v,"CONTRACT    /    %03d"% (b.sales+1),14,GREEN)
	label(v,j.client,29)
	label(v,Training.TASKS[j.task],19,FADE)
	var desc:=["Forecast inventory from weekly orders.","Route customer mail to the right team.","Sort optical parts by surface finish."]
	var copy:=label(v,desc[j.task],16)
	copy.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	v.add_child(HSeparator.new())
	metric(v,"Validation accuracy","≥ %d%%"%j.target)
	metric(v,"Inference latency","≤ %d ms"%j.limit)
	metric(v,"Delivery payout","$%d"%j.reward,GREEN)
	v.add_child(HSeparator.new())
	label(v,"WORKFLOW",14,FADE)
	for i in 4:
		var done:bool=[b.active,b.connected,not b.result.is_empty() and b.remaining==0,false][i]
		label(v,("OK   " if done else "0%d    "%(i+1))+["Accept client brief","Assemble and connect PC","Train and evaluate","Deliver model"][i],16,GREEN if done else WHITE)
	button(v,("Open training" if b.connected else "Open workbench") if b.active else "Accept contract",func()->void:
		b.active=true
		page=2 if b.connected else 1,true)
	label(v,"All performance values are simulated.",14,FADE)

func install(tier:int) -> void:
	notice=b.fit(slot,tier)
	if notice.is_empty() and b.slots.has(-1): slot=b.slots.find(-1)

func hardware(v:Control) -> void:
	var t:=b.hardware.totals(b.slots)
	label(v,"WORKBENCH    /    %d OF 6"%(6-b.slots.count(-1)),14,GREEN)
	for r in 2:
		var h:=row(v)
		for i in range(r*3,r*3+3):
			var title:String="Empty" if b.slots[i]<0 else b.hardware.part(i,b.slots[i]).title
			var btn:=button(h,Hardware.SLOTS[i]+"\n"+title,func()->void:slot=i,i==slot)
			btn.custom_minimum_size.y=56
	metric(v,"Power draw","%d / %d W"%[t.watts,t.power],GOLD if t.watts>t.power else GREEN)
	metric(v,"Thermal load","%d / %d"%[t.heat,t.cooling],GOLD if t.heat>t.cooling else GREEN)
	v.add_child(HSeparator.new())
	label(v,Hardware.SLOTS[slot].to_upper()+"    /    SELECT PART",14,FADE)
	for tier in 4:
		if tier>0 and b.sales==0: break
		if tier>1 and (b.lab==0 or slot not in [1,2]): break
		var p:=b.hardware.part(slot,tier)
		var price:String="Owned" if slot+6*tier in b.owned else "$%d"%p.price
		var stat:String=["Socket "+p.bus,"%s • %d CU"%[p.bus,p.compute],"%d CU"%p.compute,"%d GB"%p.memory,"%d W"%p.capacity,"%d heat"%p.capacity][slot]
		button(v,("Make " if tier>1 else "")+p.title+"   /   "+stat+"    •    "+price,install.bind(tier),false,"%s   •   %d W   •   %d heat   •   %d bandwidth"%[p.bus,p.watts,p.heat,p.bandwidth])
	if not b.sales: label(v,"Advanced parts unlock after delivery 01.",15,FADE)
	button(v,"Connect power & cooling",func()->void:
		notice=b.plug()
		if not notice: page=2,true)

func train(v:Control) -> void:
	var j:=b.job()
	label(v,"SIMULATION    /    "+Training.TASKS[j.task].to_upper(),14,GREEN)
	if not b.active or not b.connected:
		label(v,"Connect the rig." if b.active else "Accept a contract first.",20)
		button(v,"Back to setup",func()->void:page=1 if b.active else 0,true)
		return
	var r:=b.forecast() if b.result.is_empty() else b.result
	if b.result.is_empty():
		var names:=["Records","Data quality","Model","Epochs"]
		var options:=[["10k","20k","30k"],["Raw","Clean","Curated"],["Micro","Base","Large"],["2","4","6","8"]]
		for i in 4:
			var h:=row(v)
			label(h,names[i],15,FADE).custom_minimum_size.x=109
			for k in 3+(1 if i==3 else 0):
				var value:=k if i<3 else 2*(k+1)
				button(h,options[i][k],func()->void:b.cfg[i]=value,b.cfg[i]==value)
		var ram:int=b.hardware.totals(b.slots).memory
		metric(v,"Memory","%d / %d GB"%[r.memory,ram],GOLD if r.memory>ram else WHITE)
		metric(v,"Duration","%d s"%r.duration)
		label(v,"FORECAST",14,FADE)
	elif b.remaining>0:
		timer=label(v,"Training…",25)
		meter=ProgressBar.new()
		meter.custom_minimum_size.y=28
		v.add_child(meter)
		var h:=row(v)
		for rate in [1,4,16]:
			button(h,"%d×"%rate,func()->void:speed=rate,speed==rate)
		return
	else:
		label(v,"Ready to ship" if r.pass else "Target missed",26,GREEN if r.pass else GOLD)
	metric(v,"Accuracy","%d%%  /  ≥ %d%%"%[r.accuracy,j.target],GREEN if r.accuracy>=j.target else GOLD)
	metric(v,"Latency","%d  /  ≤ %d ms"%[r.latency,j.limit],GREEN if r.latency<=j.limit else GOLD)
	metric(v,"Energy + data","$%d + $%d"%[r.cost-b.cfg[1]*12,b.cfg[1]*12])
	metric(v,"Run profit","$%d"%((j.reward if r.pass else 0)-r.cost))
	if not b.result:
		button(v,"Start training    /    $%d"%r.cost,func()->void:notice=b.start(),true)
	elif r.pass:
		button(v,"Deliver model    +$%d"%j.reward,func()->void:
			if b.sell(): page=3,true)
	else:
		button(v,"Discard and retune",func()->void:b.result={},true)

func lab(v:Control) -> void:
	label(v,"LABORATORY    /    LEVEL %d"%(b.lab+1),14,GREEN)
	label(v,"Studio expansion",25)
	label(v,"01    Deliver a model to unlock new parts.\n02    Add a rack and fabricate CPU & GPU.\n03    Add a second rack for faster runs.",15,FADE)
	if b.lab<2:
		button(v,"Expand lab    /    $200",func()->void:
			if b.upgrade(): world.build_room(b.lab,b.decor)
			else: notice="Make a sale and keep at least $%d."%(200+b.reserve()),true)
	if b.lab>0:
		button(v,"Remove plants" if b.decor else "Add plants",func()->void:
			b.decor=not b.decor
			world.build_room(b.lab,b.decor))
	v.add_child(HSeparator.new())
	metric(v,"Training speed","%.1f×"%(1.0+b.lab*.5))
	metric(v,"Chip fabrication","Unlocked" if b.lab else "Locked")
	button(v,"View next brief" if not b.active else "Current brief",func()->void:page=0)

func _process(delta:float) -> void:
	if b.remaining<=0: return
	b.advance(delta*speed*(1.0+b.lab*.5))
	if meter:
		timer.text="Training   /   %d s left"%ceili(b.remaining)
		meter.value=100*(1-b.remaining/b.result.duration)
	last_save+=delta
	if last_save>=1:
		Save.write(b,save_path)
		last_save=0
	if b.remaining==0:
		beep(990)
		page=2
		refresh()

func _unhandled_key_input(e:InputEvent) -> void:
	if e is InputEventKey and e.pressed and e.keycode>=KEY_1 and e.keycode<=KEY_4:
		page=e.keycode-KEY_1
		notice=""
		refresh()
