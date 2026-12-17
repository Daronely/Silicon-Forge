extends SceneTree

var b:=Business.new()
var errors:=0
var checks:=0

func check(ok:bool,what:String) -> void:
	checks+=1
	if not ok:
		errors+=1
		printerr("FAIL ",what)

func update() -> void:
	b.story.update(b)

func install(i:int) -> void:
	check(b.order(i)=="","order %d cash %d"%[i,b.cash])
	b.progress(30)
	if not b.site.ready(i):
		check(b.site.put(i,0),"place %d"%i)
		b.progress(30)
	update()

func ship(i:int,config:Array) -> void:
	check(b.begin_story(i),"start %d current %d"%[i,b.story.current()])
	b.cfg=config
	var expected:=b.forecast()
	check(expected.pass,"feasible %d %s"%[i,str(expected)])
	check(b.start()=="","fund %d"%i)
	b.advance(10000)
	check(b.sell(),"deliver %d"%i)
	update()

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	for i in 3: install(i)
	for i in 3: b.site.wire(i,Site.LINKS[i])
	check(b.plug()=="","boot")
	update()
	ship(2,[0,1,0,4])
	check(not b.accept(0,false).is_empty() and not b.active,"starter cannot farm inbox")
	check(ForgeConsole.run(b,"accept 2",false).contains("Pro") and not b.active,"shell gate")
	check(not b.can_repair(),"no repair farming")
	install(6)
	b.active=true
	b.cfg=[0,0,0,2]
	var before:=b.cash
	check(b.start()=="" and not b.result.pass,"failed run")
	b.advance(30)
	check(not b.sell() and b.cash<before and b.active,"failure charged")
	check(ForgeConsole.run(b,"discard",false)=="OK","retry")
	b.cfg=[0,1,0,4]
	check(b.start()=="","second run")
	b.advance(30)
	check(b.sell(),"second sale")
	update()
	check(b.story.chapter==1,"workshop")
	check(b.fit(5,1)=="" and b.fit(4,1)=="" and b.plug()=="","cooling and power")
	check(b.fabricate([1,1,1,0])=="" and b.fit(1,4)=="" and b.plug()=="","design and install")
	install(3)
	b.site.wire(3,Site.LINKS[3])
	check(b.database_query("region").contains("512 -> 64"),"Nika returns")
	update()
	check(b.accept(0,false)=="","one workshop side job")
	b.cfg=[2,2,0,6]
	check(b.start()=="","side training")
	b.advance(9999)
	check(b.sell() and b.story.orders_left(b)==0,"limited side sales")
	check(b.accept(1,false)!="" and b.accept(2,false)!="","same quota for all clients")
	var tmp:="user://quota-test.json"
	check(Save.write(b,tmp),"quota save")
	b=Business.new()
	check(Save.read_into(b,tmp) and b.accept(0,false)!="","quota survives reload")
	DirAccess.remove_absolute(tmp)
	check(b.fit(1,0)=="" and b.plug()=="" and not b.begin_story(8),"swapping back fails")
	check(b.fit(1,4)=="" and b.plug()=="","restore custom")
	var ui:Node=load("res://scenes/lab.tscn").instantiate()
	ui.test_dir="user://bench-test-"
	root.add_child(ui)
	ui.session=true
	ui.b=b
	ui.go("missions")
	ui.continue_mission()
	ui.refresh()
	check(ui.page=="bench" and not b.active,"load challenge required")
	ui._process(2)
	check(ui.bench.stage==0,"underclock fails")
	for level in Bench.PHASES:
		ui.bench.load_slider.value=level
		ui.bench.fan_slider.value=95
		ui._process(1)
		ui.open_drawer()
		ui._process(5)
		check(ui.page=="bench" and ui.bench.hold==1.0,"drawer pauses bench")
		ui.close_drawer()
		ui._process(.7)
	check(ui.page=="train" and b.story.special==8,"mission opens after stable run")
	ui.queue_free()
	await process_frame
	DirAccess.remove_absolute("user://bench-test-1.json")
	b.cfg=[2,2,0,6]
	var funds:=b.cash
	check(b.fit(1,0)=="" and b.plug()=="" and b.start()!="" and b.cash==funds,"weak chip after accepting blocked before charge")
	check(b.fit(1,4)=="" and b.plug()=="","restore relay hardware")
	check(b.start()=="","start relay")
	b.advance(9999)
	check(b.sell(),"relay delivered")
	update()
	check(b.story.chapter==2,"Vela")
	check(not b.begin_story(11) and b.story.gate(b,11,false).contains("Compute"),"Vela compute gate")
	check(b.fit(2,1)=="" and b.plug()=="","GPU")
	ship(11,[2,2,0,6])
	check(b.begin_story(12),"overfit mission")
	b.cfg=[0,2,0,8]
	check(not b.forecast().pass and b.failure(false).contains("4 epochs"),"overfit rule")
	check(b.start()=="","early stop run")
	var paid:=b.cash
	check(not b.stop_early(),"cannot stop before second epoch")
	b.advance(b.remaining*.55)
	check(b.stop_early() and b.cfg[3]==4 and b.cash==paid and b.sell(),"avoid overfit at checkpoint")
	update()
	ship(13,[2,2,2,8])
	check(b.story.chapter==3,"server phase")
	install(4)
	install(5)
	b.site.wire(4,Site.LINKS[4])
	check(b.add_server()=="" and b.add_server()=="","buy servers")
	b.host(21)
	b.workers=1
	update()
	install(7)
	install(8)
	check(b.story.chapter==4,"empire")
	check(b.fabricate([3,1,2,0])=="" and b.fit(1,5)=="" and b.plug()=="","advanced design")
	update()
	check(b.begin_story(21) and b.story.requirement(b,false)!="","power cap")
	b.cancel()
	check(b.fit(2,0)=="" and b.plug()=="","efficient GPU")
	ship(21,[2,2,0,6])
	check(b.fit(2,1)=="" and b.plug()=="","restore GPU")
	ship(22,[2,2,2,8])
	check(b.begin_story(23) and b.story.requirement(b,false)!="","final workers")
	b.workers=2
	b.story.difficulty=2
	check(b.start()=="" and b.result.pass,"benchmark")
	b.advance(b.remaining*.4)
	check(b.stressed() and b.clock_rate()<b.multiplier(),"throttle")
	var file:="user://benchmark-test.json"
	check(Save.write(b,file),"save")
	b=Business.new()
	check(Save.read_into(b,file) and b.stressed() and b.story.difficulty==2 and b.story.special==23,"resume benchmark")
	DirAccess.remove_absolute(file)
	b.repair()
	check(not b.stressed() and b.clock_rate()==b.multiplier()*2,"repair")
	b.advance(9999)
	check(b.sell(),"win")
	update()
	check(b.story.chapter==5 and b.story.flags_to_count()==24,"sandbox")
	before=b.cash
	update()
	check(b.cash==before,"no repeat payout")
	b.cash=0
	b.repair()
	check(b.cash==45,"recovery")
	check(b.accept(0,false)=="" and b.story.orders_left(b)==-1,"unlimited sandbox")
	b.cancel()
	b.story.chapter=3
	b.earnings=955
	b.site.db_jobs=12
	b.workers=0
	check(b.host(999)==5 and b.host(1000)==0,"rental limit")
	b.site.db_wait=0
	check(b.database_query("region")=="Quota","database limit")
	for i in 25: b.repair()
	check(b.cash<b.reserve()+395,"repair cap")
	var board:=TraceBoard.new()
	root.add_child(board)
	board.visit(board.points[0])
	board.visit(board.points[3])
	check(board.progress==0,"wrong route")
	for point in board.points: board.visit(point)
	check(board.progress==6,"trace")
	board.queue_free()
	print("%d campaign checks, %d failures"%[checks,errors])
	quit(1 if errors else 0)
