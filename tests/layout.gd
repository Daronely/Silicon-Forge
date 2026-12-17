extends SceneTree

var errors:=0
var screens:=0

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var ui:Node=load("res://scenes/lab.tscn").instantiate()
	ui.test_dir="user://layout-test-"
	root.add_child(ui)
	ui.session=true
	ui.b.cash=5000
	ui.b.sales=6
	ui.b.site.migrate(2,true)
	ui.b.lab=2
	for i in 4: ui.b.add_server()
	ui.b.fabricate([3,2,2,1])
	for i in 6: ui.b.fit(i,1)
	ui.b.plug()
	ui.b.active=true
	ui.b.offer=2
	for lang in [true,false]:
		ui.b.active=true
		ui.b.sales=6
		ui.prefs.fa=lang
		for page in ["menu","settings","new","load","confirm","home","store","brief","lab","train","rig","chip","wire","terminal","market","help","bench","missions","trace","fault","shell","data","upgrade","intro","placement","first","reward","active"]:
			ui.welcome=false
			if page in ["shell","data","upgrade","first","reward","active"]:
				ui.b.active=page=="active"
				ui.b.sales=1 if page=="reward" else 0
				ui.go("terminal")
				ui.open_tab({"shell":3,"data":1,"upgrade":2}.get(page,0))
				if page=="reward": ui.receipt=320
				ui.refresh()
			elif page=="trace":
				ui.b.cash=10
				ui.go("trace")
				ui.b.cash=5000
			elif page=="fault":
				ui.b.cfg=[2,2,2,8]
				ui.b.story.difficulty=2
				ui.b.start()
				ui.b.advance(ui.b.remaining*.35)
				ui.go("train")
			elif page=="intro":
				ui.b.result={}
				ui.b.remaining=0
				ui.b.sales=0
				ui.welcome=true
				ui.go("home")
			elif page=="placement":
				ui.b.site.state[6]=Site.BOXED
				ui.pick_up(6)
				ui.refresh()
			else: ui.go(page)
			if page=="market":
				ui.order_page=1
				ui.refresh()
			if page=="rig":
				ui.slot=1
				ui.refresh()
			await process_frame
			await process_frame
			if page=="fault":
				ui.b.remaining=0
				ui.b.result={}
			screens+=1
			for panel in ui.hud.get_children():
				if not panel is Panel: continue
				var content:Control=panel.get_child(0)
				var extent:=content.position+content.size
				if extent.x>panel.size.x or extent.y>panel.size.y:
					printerr("Overflow ",page," fa=",lang," ",extent," vs ",panel.size)
					errors+=1
	DirAccess.remove_absolute(ui.path(1))
	ui.queue_free()
	await process_frame
	print("%d layouts, %d failures"%[screens,errors])
	quit(1 if errors else 0)
