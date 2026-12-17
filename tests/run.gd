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
	var scene:Node=load("res://scenes/lab.tscn").instantiate()
	scene.save_path=file
	root.add_child(scene)
	scene.b=Business.new()
	scene.refresh()
	click(scene,"Accept contract")
	for i in 6: click(scene,"Owned")
	click(scene,"Connect power")
	click(scene,"Start training")
	click(scene,"16×")
	scene._process(2.0)
	click(scene,"Deliver model")
	click(scene,"Expand lab")
	check(scene.b.lab==1 and scene.b.sales==1,"UI loop")
	scene.queue_free()
	DirAccess.remove_absolute(file)
	await process_frame
	print("%d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)

func click(scene:Node,fragment:String) -> void:
	for btn in scene.hud.find_children("*","Button",true,false):
		if btn.text.contains(fragment):
			btn.pressed.emit()
			return
	check(false,"missing button "+fragment)
