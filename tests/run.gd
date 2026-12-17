extends SceneTree

var failures:=0
var checks:=0

func check(ok:bool,what:String) -> void:
	checks+=1
	if not ok:
		printerr("FAIL ",what)
		failures+=1

func _initialize() -> void:
	call_deferred("test")

func test() -> void:
	var b:=Business.new()
	check(not b.plug().is_empty(),"incomplete")
	check(not b.fit(1,0).is_empty(),"empty home")
	check(b.cash==750 and b.owned.is_empty(),"no starter gear")
	for i in 3: check(b.order(i)=="","order")
	check(b.cash==310 and b.order(0)!="","no duplicate billing")
	b.progress(3)
	var shipping:="user://shipping-test.json"
	var snapshot:=Business.new()
	check(Save.write(b,shipping) and Save.read_into(snapshot,shipping) and snapshot.site.times[1]==5,"delivery resume")
	var in_transit:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(shipping))
	in_transit.saved_at-=30
	var delivery:=FileAccess.open(shipping,FileAccess.WRITE)
	delivery.store_string(JSON.stringify(in_transit))
	delivery.close()
	check(Save.read_into(snapshot,shipping) and snapshot.site.state[1]==Site.BOXED,"offline delivery")
	DirAccess.remove_absolute(shipping)
	b.progress(5)
	check(not b.site.install(1),"desk needed")
	check(b.site.install(0,2),"place desk")
	b.progress(6)
	check(b.site.install(1) and b.site.install(2),"assembly")
	b.progress(8)
	check(not b.site.basic(),"PC under construction")
	b.progress(1)
	check(b.site.basic() and b.plug()=="Missing cables.","unwired")
	check(not b.site.wire(0,1),"reject video socket")
	for i in 3: check(b.site.wire(i,Site.LINKS[i]),"match wire")
	check(not b.site.wire(0,2),"reject duplicate")
	for i in 6: check(b.fit(i,0).is_empty(),"starter")
	check(b.plug().is_empty(),"power")
	var hw:=b.hardware
	check(hw.check([0,1,0,0,0,0]).contains("socket"),"socket")
	check(hw.check([0,0,1,0,0,0]).contains("Power"),"watts")
	check(hw.check([0,0,1,0,1,0]).contains("Thermal"),"thermal")
	check(hw.check([1,1,1,1,1,1])=="","advanced")
	check(hw.part(2,2).watts<hw.part(2,3).watts,"custom")
	b.active=true
	b.cfg=[2,1,2,4]
	check(b.start().contains("RAM"),"memory")
	b.cfg=[0,1,0,4]
	var r:=b.forecast()
	check(r==b.forecast() and r.accuracy==83 and r.latency==18 and r.duration==6,"deterministic forecast")
	b.cash=0
	check(b.start().contains("funds"),"insufficient funds")
	b.cash=400
	check(b.start()=="" and b.cash==400-r.cost,"debit")
	b.advance(2)
	check(not b.sell(),"too early")
	var file:="user://roundtrip-test.json"
	check(Save.write(b,file),"save")
	var c:=Business.new()
	check(Save.read_into(c,file) and c.remaining==4 and c.slots==b.slots and c.connected,"resume")
	DirAccess.remove_absolute(file)
	c.advance(9)
	check(c.sell() and c.cash==400-r.cost+320 and not c.sell(),"sell once")
	check(c.order(4)=="" and c.lab==0,"timed expansion")
	c.progress(14)
	check(c.lab==1,"expansion")
	check(c.fit(2,2)=="" and c.cash==400-r.cost+120-hw.part(2,2).price,"fabrication cost")
	var stats:=hw.totals(b.slots)
	for n in 18:
		var j:=Training.contract(n)
		var best:=Training.evaluate(stats,j,[2,2,0,6])
		check(best.pass and best.memory<=8 and best.cost<200,"achievable %d"%n)
		check(not Training.evaluate(stats,j,[0,0,0,2]).pass,"reject low accuracy")
	check(Training.evaluate(stats,b.job(),[0,1,0,8]).accuracy<r.accuracy,"overfit")
	var legacy:={"schema":1}
	for k in Save.OLD: legacy[k]=b.get(k)
	var stream:=FileAccess.open(file,FileAccess.WRITE)
	stream.store_string(JSON.stringify(legacy))
	stream.close()
	var migrated:=Business.new()
	check(Save.read_into(migrated,file) and migrated.cash==b.cash and migrated.remaining==b.remaining,"legacy migration")
	DirAccess.remove_absolute(file)
	var v2:={"schema":2,"workers":0,"designs":[]}
	for k in Save.KEYS: v2[k]=b.get(k)
	stream=FileAccess.open(file,FileAccess.WRITE)
	stream.store_string(JSON.stringify(v2))
	stream.close()
	check(Save.read_into(migrated,file) and migrated.site.basic() and migrated.site.gui() and migrated.site.powered,"version 2 migration")
	DirAccess.remove_absolute(file)
	var cpu:=Business.new()
	var spec:=[1,1,1,0]
	check(cpu.fabricate(spec)=="" and cpu.cash==574,"custom cost")
	check(cpu.fabricate(spec)!="","duplicate design")
	cpu.site.migrate(0,false)
	check(cpu.fit(0,0)=="" and cpu.fit(1,4)=="" and cpu.hardware.part(1,4).compute==31,"custom install")
	check(Hardware.design([1,2,1,0]).watts>Hardware.design(spec).watts,"clock power")
	check(Hardware.design([1,1,2,0]).watts<Hardware.design(spec).watts,"process efficiency")
	check(Save.write(cpu,file) and Save.read_into(migrated,file) and migrated.hardware.part(1,4).title=="SF-8A32-7","custom restore")
	DirAccess.remove_absolute(file)
	cpu.cash=1000
	cpu.sales=1
	check(cpu.buy(3)!="","shop locked")
	cpu.sales=2
	cpu.slots[3]=1
	cpu.story.update(cpu)
	check(cpu.buy(3)=="" and cpu.cash==860 and cpu.buy(3)!="","store")
	check(cpu.add_server()!="" and cpu.order(4)=="","hosting locked")
	cpu.progress(14)
	check(cpu.order(5)=="","rack order")
	cpu.progress(8)
	check(cpu.site.install(5),"rack install")
	cpu.progress(7)
	check(cpu.add_server()=="","hosting unlock")
	check(cpu.host(19)==0 and cpu.host(1)==12 and cpu.earnings==12,"hosting rate")
	cpu.workers=1
	check(cpu.host(20)==0 and cpu.multiplier()==2.25,"worker allocation")
	for n in 18:
		cpu.sales=n
		for i in 3:
			var contract:=cpu.contract(i)
			if n>=3 and i==2:
				var pro:=hw.totals([1,1,1,1,1,1])
				check(Training.evaluate(pro,contract,[2,2,2,8]).pass,"pro offer %d"%n)
			else: check(Training.evaluate(stats,contract,[2,2,0,6]).pass,"offer %d %d"%[n,i])
	var scene:Node=load("res://scenes/lab.tscn").instantiate()
	scene.test_dir="user://ui-test-"
	root.add_child(scene)
	scene.prefs.fa=false
	scene.refresh()
	click(scene,"New game")
	click(scene,"Slot 1")
	if scene.page=="confirm": click(scene,"Replace")
	check(scene.page=="home" and not scene.world.rig.visible,"new game")
	check(scene.welcome,"intro appears")
	click(scene,"Show me")
	click(scene,"Starter kit")
	scene.go("market")
	scene.build_buttons[3].pressed.emit()
	scene._process(9)
	scene.go("home")
	var parcel:Vector3=scene.world.packages[0]
	var pointer:Vector2=scene.world.cam.unproject_position(parcel)
	check(scene.world.package_at(pointer)==0,"pick crate on floor")
	scene.world.picked.emit(0)
	check(scene.page=="place" and scene.b.site.state[0]==Site.BOXED,"holding")
	click(scene,"Put it back")
	check(scene.b.site.state[0]==Site.BOXED and scene.b.cash==225,"cancel preserves package")
	for item in [0,1,2,3]:
		scene.world.picked.emit(item)
		check(scene.page=="place","start placement %d"%item)
		var spot:int=[4,1,1,0][item]
		var location:Vector3=scene.world.markers[spot].global_position
		var mouse:=InputEventMouseButton.new()
		mouse.button_index=MOUSE_BUTTON_LEFT
		mouse.position=scene.world.cam.unproject_position(location)
		mouse.pressed=true
		scene.world._unhandled_input(mouse)
		check(scene.page=="home" and scene.b.site.state[item]==Site.BUILDING,"single click placement")
		if item==0: scene._process(7)
	scene._process(10)
	check(scene.b.site.basic() and scene.b.cash==225,"delivery loop")
	click(scene,"Power on")
	check(scene.page=="wire" and not scene.b.connected,"boot into wiring")
	check(not scene.bay.attempt(1,1),"wrong jack")
	for i in 4: check(scene.bay.attempt(i,Site.LINKS[i]),"connect")
	click(scene,"Power on")
	check(scene.page=="terminal","terminal boot")
	scene.go("train")
	check(scene.page=="terminal","no desktop shortcut")
	click(scene,"Database")
	click(scene,"index region")
	check(scene.b.site.db_jobs==1 and scene.b.cash==240,"database payment")
	check(scene.b.database_query("client")=="Busy","cooldown")
	check(OrderDatabase.execute(0,"client").is_empty(),"wrong index")
	check(OrderDatabase.execute(0,"region").matches==64,"hash index results")
	check(ForgeConsole.run(scene.b,"status",false).contains("ONLINE"),"network status")
	check(ForgeConsole.run(scene.b,"help | train",false).contains("jobs") and not scene.b.active,"commands isolated")
	click(scene,"Client work")
	click(scene,"Accept 1")
	click(scene,"Train")
	scene._process(10)
	click(scene,"Deliver")
	check(scene.b.sales==1 and scene.b.cash==545,"shell sale")
	click(scene,"Spend my earnings")
	click(scene,"Desktop upgrade")
	scene.build_buttons[6].pressed.emit()
	scene._process(10)
	scene.build_buttons[6].pressed.emit()
	scene.drop_off(6,0)
	scene._process(9)
	check(scene.b.site.gui() and scene.b.slots[3]==1,"desktop unlock")
	scene.go("home")
	for target in ["brief","rig","wire"]:
		var point:Vector3={"brief":Vector3(0,2.6,-1.4),"rig":Vector3(1.8,2.5,.4),"wire":Vector3(3.12,2.44,-3.04)}[target]
		check(scene.world.point_at(scene.world.cam.unproject_position(point))==target,"hit "+target)
	click(scene,"Monitor")
	check(scene.page=="brief","desktop boot")
	click(scene,"Accept contract")
	click(scene,"Start training")
	scene._process(10.0)
	click(scene,"Deliver model")
	check(scene.b.sales==2,"desktop loop")
	scene.hud.find_child("QuickMenu",true,false).pressed.emit()
	click(scene,"Main menu")
	click(scene,"Save as")
	click(scene,"Slot 2")
	if scene.page=="confirm": click(scene,"Replace")
	scene.hud.find_child("QuickMenu",true,false).pressed.emit()
	click(scene,"Main menu")
	click(scene,"New game")
	click(scene,"Slot 1")
	check(scene.page=="confirm","overwrite confirmation")
	click(scene,"Replace")
	check(scene.b.sales==0,"new independent business")
	scene.hud.find_child("QuickMenu",true,false).pressed.emit()
	click(scene,"Main menu")
	click(scene,"Load game")
	click(scene,"Slot 2")
	check(scene.b.sales==2 and scene.save_id==2,"load other slot")
	var from_disk:=Business.new()
	check(Save.read_into(from_disk,scene.path(2)) and from_disk.sales==2,"autosave")
	var custom:=Site.new()
	custom.state[0]=Site.BOXED
	check(not custom.put(0,-1) and custom.put(0,8),"validate location")
	var restored:=Site.new()
	check(restored.restore(JSON.parse_string(JSON.stringify(custom.pack()))) and restored.bench_offset()==custom.bench_offset(),"placement restored")

	scene.hud.find_child("QuickMenu",true,false).pressed.emit()
	click(scene,"CPU design")
	for k in 4:
		scene.spec[0]=k
		scene.refresh()
		var drawn:=0
		for child in scene.world.chip.get_children():
			if str(child.name).begins_with("Core"): drawn+=1
		check(drawn==(k+1)*4 and scene.world.die_count==drawn,"core layout %d"%k)
		await process_frame
	scene.spec[0]=1
	scene.refresh()
	click(scene,"Fabricate for")
	click(scene,"Find in case")
	check(scene.cpu_page==1,"locate custom")
	click(scene,"SF-8A32-7")
	check(scene.b.slots[1]==4,"installed custom")
	scene.prefs.fa=true
	scene.go("home")
	click(scene,"روشن کردن")
	check(scene.page=="brief","Persian UI")
	scene.go("chip")
	scene.go("market")
	click(scene,"بازگشت")
	check(scene.page=="chip","previous panel")
	scene.go("home")
	scene.b.cash+=37
	scene._process(16)
	check(Save.read_into(from_disk,scene.path(2)) and from_disk.cash==scene.b.cash,"periodic autosave")
	for n in [1,2]: DirAccess.remove_absolute(scene.path(n))
	scene.queue_free()
	await process_frame
	print("%d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)

func click(scene:Node,fragment:String) -> void:
	for btn in scene.hud.find_children("*","Button",true,false):
		if btn.text.contains(fragment):
			btn.pressed.emit()
			return
	check(false,"missing button "+fragment)
