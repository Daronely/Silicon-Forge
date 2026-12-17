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
	check(not b.fit(1,0).is_empty(),"CPU without board")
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
	check(c.upgrade() and c.lab==1,"expansion")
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
	var cpu:=Business.new()
	var spec:=[1,1,1,0]
	check(cpu.fabricate(spec)=="" and cpu.cash==244,"custom cost")
	check(cpu.fabricate(spec)!="","duplicate design")
	check(cpu.fit(0,0)=="" and cpu.fit(1,4)=="" and cpu.hardware.part(1,4).compute==31,"custom install")
	check(Hardware.design([1,2,1,0]).watts>Hardware.design(spec).watts,"clock power")
	check(Hardware.design([1,1,2,0]).watts<Hardware.design(spec).watts,"process efficiency")
	check(Save.write(cpu,file) and Save.read_into(migrated,file) and migrated.hardware.part(1,4).title=="SF-8A32-7","custom restore")
	DirAccess.remove_absolute(file)
	cpu.cash=1000
	cpu.sales=1
	check(cpu.buy(3)=="" and cpu.cash==860 and cpu.buy(3)!="","store")
	check(cpu.add_server()!="" and cpu.upgrade() and cpu.add_server()=="","hosting unlock")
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
	for target in {"brief":Vector3(0,2.6,-1.4),"rig":Vector3(1.8,2.5,.4),"lab":Vector3(3.4,1.4,-2.6)}:
		var point:Vector3={"brief":Vector3(0,2.6,-1.4),"rig":Vector3(1.8,2.5,.4),"lab":Vector3(3.4,1.4,-2.6)}[target]
		check(scene.world.point_at(scene.world.cam.unproject_position(point))==target,"hit "+target)
	click(scene,"Monitor")
	click(scene,"Accept contract")
	check(scene.world.rig.visible and not scene.world.closed.visible,"case open")
	for i in 6: click(scene,"Owned")
	click(scene,"Connect power")
	click(scene,"Start training")
	click(scene,"16×")
	scene._process(2.0)
	click(scene,"Deliver model")
	click(scene,"Expand lab")
	check(scene.b.lab==1 and scene.b.sales==1,"UI loop")
	click(scene,"Menu")
	click(scene,"Save as")
	click(scene,"Slot 2")
	if scene.page=="confirm": click(scene,"Replace")
	click(scene,"Menu")
	click(scene,"New game")
	click(scene,"Slot 1")
	check(scene.page=="confirm","overwrite confirmation")
	click(scene,"Replace")
	check(scene.b.sales==0,"new independent business")
	click(scene,"Menu")
	click(scene,"Load game")
	click(scene,"Slot 2")
	check(scene.b.sales==1 and scene.save_id==2,"load other slot")
	click(scene,"Build")
	click(scene,"Fabricate for")
	click(scene,"Find in case")
	check(scene.cpu_page==1,"locate custom")
	click(scene,"SF-8A32-7")
	check(scene.b.slots[1]==4,"installed custom")
	scene.prefs.fa=true
	scene.go("home")
	click(scene,"مانیتور")
	check(scene.page=="brief","Persian UI")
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
