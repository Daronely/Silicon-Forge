extends Interface

var difficulty:=1
var music:=AudioStreamPlayer.new()
var chapter_view:=0
var bench:Bench
var drawer:Control
var mission_button:Button
var b:=Business.new()
var build_buttons:Dictionary={}
var counter:Label
var carrying:=-1
var terminal_tab:=0
var receipt:=0
var nika:=false
var saved_ok:=true
var save_label:Button
var journey:Array[String]=[]
var welcome:=false
var held_title:Label
var order_page:=0
var output:Label
var terminal_status:Label
var prompt:LineEdit
var log_text:=""
var mono:=FontVariation.new()
var next_tip:Label
var bay:PatchBay
var wire_status:Label
var console_line:=""
var show_db:=false
var preview:=Site.new()
var world:=World.new()
var page:="menu"
var back:="menu"
var session:=false
var save_id:=1
var pending:=0
var slot:=0
var offer:=0
var spec:=[1,1,1,0]
var cpu_page:=0
var meter:ProgressBar
var stop_button:Button
var timer:Label
var hover:Label
var wallet:Label
var server_timer:Label
var last_save:=0.0
var room_state:=[]
var test_dir:=""
const MENUS:=["menu","new","load","settings","save","confirm"]
const APPS:=["brief","train","store","lab"]

func _ready() -> void:
	setup()
	add_child(music)
	music.stream=preload("res://assets/nightlife.ogg")
	if DisplayServer.get_name()!="headless": music.play()
	set_music()
	preview.migrate(1,true)
	mono.base_font=preload("res://assets/PlexMono.ttf")
	mono.fallbacks=[FONT]
	add_child(world)
	world.frame("title",true)
	world.station.connect(go)
	world.picked.connect(func(i:int)->void:
		pick_up(i)
		refresh())
	world.placed.connect(drop_off)
	world.selected.connect(func(i:int)->void:
		slot=i
		cpu_page=0
		notice=""
		refresh())
	refresh()

func _exit_tree() -> void:
	music.stop()

func path(n:int) -> String:
	return Save.slot(n) if test_dir.is_empty() else test_dir+str(n)+".json"

func persist() -> void:
	if not session: return
	var old:=b.story.chapter
	b.story.update(b)
	if old!=b.story.chapter:
		if page=="missions": chapter_view=b.story.chapter
		if mission_button: mission_button.text=mission_text()
	saved_ok=Save.write(b,path(save_id))
	if not saved_ok: notice=tx("Save failed","ذخیره انجام نشد")
	if is_instance_valid(save_label):
		save_label.text=save_text()

func save_text() -> String:
	return tx("Saved • %d","ذخیره شد • %d")%save_id if saved_ok else tx("Retry save","تلاش دوباره")

func go(target:String) -> void:
	notice=""
	navigate(target)
	refresh()

func choose(n:int) -> void:
	if page=="load":
		var loaded:=Business.new()
		if not Save.read_into(loaded,path(n)):
			notice=tx("Cannot read this save.","این ذخیره قابل خواندن نیست.")
			return
		b=loaded
	elif page=="new" or page=="save":
		pending=n
		if FileAccess.file_exists(path(n)):
			back=page
			page="confirm"
			return
		if page=="new": b=Business.new()
	elif page=="confirm" and back=="new": b=Business.new()
	if page=="new" or (page=="confirm" and back=="new"): b.story.difficulty=difficulty
	session=true
	log_text=""
	console_line=""
	show_db=false
	order_page=0
	journey.clear()
	carrying=-1
	terminal_tab=0
	receipt=0
	welcome=not b.site.welcomed and b.site.guide and b.sales==0
	save_id=n
	offer=b.offer
	spec=[1,1,1,0]
	page="home"
	persist()

func refresh() -> void:
	drawer=null
	if is_instance_valid(prompt) and page=="terminal": console_line=prompt.text
	prompt=null
	mission_button=null
	save_label=null
	held_title=null
	output=null
	terminal_status=null
	build_buttons.clear()
	counter=null
	wire_status=null
	next_tip=null
	for c in hud.get_children():
		hud.remove_child(c)
		c.queue_free()
	stop_button=null
	meter=null
	timer=null
	wallet=null
	server_timer=null
	var title:=page in MENUS and not session
	world.persian=prefs.fa
	world.site=preview if title else b.site
	var state:=[title,b.lab,b.decor,b.light,b.servers,world.site.state.duplicate(),world.site.position,world.site.spots.duplicate(),prefs.fa,world.site.powered,world.site.cables.duplicate(),world.site.gui()]
	var changed:=state!=room_state
	if changed:
		world.build_room(1 if title else b.lab,b.decor,b.light,b.servers)
		room_state=state
	world.key_light.shadow_enabled=prefs.shadows
	world.persian=prefs.fa
	world.live=b.connected
	world.running=b.remaining>0 and page not in MENUS
	world.taking(carrying if page=="place" else -1)
	world.picking=page in ["home","rig","chip","place"] and not (welcome and page=="home")
	if page in MENUS:
		world.frame("title")
		menu()
		return
	persist()
	var stage:="desk"
	if page=="home": stage="home"
	if page=="rig":
		stage="open"
		world.assemble(b,slot)
	if page=="chip":
		stage="chip"
		world.silicon(spec)
	if page in ["wire","terminal","place"]: stage=page
	world.frame(stage,changed)
	header()
	if page=="home": home()
	elif page=="missions": mission_log()
	elif page=="bench":
		if not bench or bench.game!=b: bench=Bench.new()
		bench.game=b
		bench.render(self)
	elif page=="trace":
		if (b.remaining>0 and not b.result.get("fixed",false)) or (b.remaining==0 and b.can_repair()): trace()
		else:
			page="missions"
			chapter_view=b.story.chapter
			mission_log()
	elif page=="place": placement_hud()
	elif page=="wire": wiring()
	elif page=="terminal": terminal()
	else:
		var v:=panel(779,100,481,680,20)
		if page in APPS:
			var tabs:=row(v)
			var names:=[tx("Jobs","سفارش"),tx("Train","آموزش"),tx("Shop","فروشگاه"),tx("Lab","مرکز داده")]
			for i in 4: button(tabs,names[i],navigate.bind(APPS[i]),page==APPS[i],"",40,16)
			line(v)
		match page:
			"market": market(v)
			"help": help_panel(v)
			"brief": brief(v)
			"train": train(v)
			"rig": hardware(v)
			"chip": designer(v)
			"store": store(v)
			"lab": lab(v)
		var foot:=panel(20,686,738,94,15)
		label(foot,notice if notice else guidance(),17,GOLD if notice else GREEN,true)
		label(foot,tx("R  Reset view     /     Esc  Home     /     1–4  Monitor apps","بازنشانی دوربین R     •     خانه Esc     •     برنامه‌های مانیتور ۱ تا ۴"),15,FADE)

func guidance() -> String:
	if page=="market": return Tutorial.objective(b,prefs.fa) if b.site.guide and b.sales==0 else tx("When the parcel arrives, choose a spot in the room.","بعد از رسیدن بسته، جای نصب را در اتاق انتخاب کن.")
	if page=="chip":
		return tx("Select specifications. Build the chip and fit it in the case.","مشخصات را انتخاب کن، پردازنده را بساز و در کیس نصب کن.")
	if page=="rig" and b.result: return tx("Finish the current run before swapping parts.","پیش از تعویض قطعات، تکلیف مدل قبلی را مشخص کن.")
	if page=="rig" and slot==1: return tx("Match socket letters. CU measures computing power.","حرف سوکت پردازنده و برد باید یکی باشد. CU یعنی توان پردازش.")
	if page=="rig":
		var issue:=b.hardware.check(b.slots)
		if issue: return explain(issue)
		return tx("Select a part. Compare power and cooling before turning on.","قطعه را انتخاب کن. قبل از روشن کردن، برق و گرما را بررسی کن.")
	if page=="train" and b.active and b.connected and not b.result:
		return tx("Green metrics meet the contract. Extra epochs may hurt accuracy.","اعداد سبز یعنی هدف تأمین شده. دورهای زیاد ممکن است دقت را کم کند.")
	return Tutorial.hint(b,prefs.fa)

func navigate(target:String) -> void:
	if target=="missions": chapter_view=b.story.chapter
	if target=="home":
		journey.clear()
	if target not in MENUS and target!="home":
		welcome=false
		b.site.welcomed=true
	if target!="home" and page not in MENUS and target not in MENUS and target!=page and page!="place":
		if journey.is_empty() or journey.back()!=page: journey.append(page)
		if journey.size()>10: journey.pop_front()
	if target=="terminal" or target=="brief": open_tab(0)
	if target in APPS or target=="terminal":
		if not b.site.basic():
			page="market"
			order_page=0
			notice=route_hint()
			return
		if not b.connected:
			power()
			return
		if not b.site.gui(): target="terminal"
	if target=="rig" and not b.site.ready(1):
		target="market"
		order_page=0
	if target=="wire" and not b.site.basic():
		target="market"
		order_page=0
	if target=="chip" and not b.site.basic():
		target="market"
		notice=tx("Finish the desk, PC and monitor to open the workshop.","برای باز شدن کارگاه میز، کیس و مانیتور را نصب کن.")
	if target=="market": order_page=0
	page=target
	if page=="brief": offer=b.offer
	if page=="rig":
		slot=maxi(0,b.slots.find(-1))
		cpu_page=0

func menu() -> void:
	var v:=panel(40,40,455,720,32,"101e34fa")
	var brand:=row(v)
	brand.layout_direction=Control.LAYOUT_DIRECTION_LTR
	var logo:=TextureRect.new()
	logo.texture=preload("res://assets/forge.svg")
	logo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	logo.custom_minimum_size=Vector2(46,46)
	brand.add_child(logo)
	label(brand,"S I L I C O N   /   F O R G E",20,GREEN,true)
	space(v,0 if session else 12)
	if page=="menu":
		label(v,tx("Silicon Forge","سیلیکون فورج"),47,WHITE,true)
		label(v,tx("From a home PC to a data center","از یک رایانه خانگی تا مرکز داده"),20,FADE)
		space(v,0 if session else 18)
		if session:
			button(v,tx("Resume","ادامه بازی"),navigate.bind("home"),true,"",54,20)
			button(v,tx("Save as","ذخیره بازی"),navigate.bind("save"),false,"",49,19)
		button(v,tx("New game","بازی جدید"),navigate.bind("new"),not session,"",54,20)
		button(v,tx("Load game","بارگذاری بازی"),navigate.bind("load"),false,"",49,19)
		button(v,tx("Settings","تنظیمات"),navigate.bind("settings"),false,"",49,19)
		button(v,tx("Quit","خروج"),func()->void:
			persist()
			music.stop()
			get_tree().quit(),false,"",49,19)
		space(v,10)
		line(v)
		languages(v)
		label(v,"HOME LAB     /     v0.6.0",14,FADE)
	elif page=="settings":
		label(v,tx("Settings","تنظیمات"),33,WHITE,true)
		languages(v)
		metric(v,tx("Display","نمایش"),tx("Fullscreen","تمام صفحه") if prefs.full else tx("Window","پنجره‌ای"))
		var h:=row(v)
		for i in 2:
			button(h,[tx("Window","پنجره‌ای"),tx("Fullscreen","تمام صفحه")][i],func()->void:prefs.full=i==1,prefs.full==(i==1))
		label(v,tx("Window resolution","وضوح پنجره"),17,FADE)
		for j in 2:
			h=row(v)
			h.layout_direction=Control.LAYOUT_DIRECTION_LTR
			for i in range(j*3,j*3+3):
				var res:Vector2i=Preferences.SIZES[i]
				button(h,"%d × %d"%[res.x,res.y],func()->void:
					prefs.resolution=i
					prefs.full=false,prefs.resolution==i and not prefs.full,"",40,15)
		v.add_theme_constant_override("separation",6)
		var music_row:=row(v)
		var volume_text:=label(music_row,"",16,GREEN)
		var slider:=HSlider.new()
		slider.layout_direction=Control.LAYOUT_DIRECTION_LTR
		slider.custom_minimum_size=Vector2(210,36)
		slider.value=prefs.music
		slider.value_changed.connect(func(value:float)->void:
			prefs.music=int(value)
			volume_text.text=tx("Music  %d%%","موسیقی  %d%%")%prefs.music
			set_music())
		volume_text.text=tx("Music  %d%%","موسیقی  %d%%")%prefs.music
		music_row.add_child(slider)
		label(v,"Retroracing Nightlife   /   Bogart VGM   •   CC BY 4.0",14,FADE)
		metric(v,tx("Master volume","صدای کل"),"%d%%"%(prefs.volume*25))
		h=row(v)
		for i in 5: button(h,str(i*25),func()->void:prefs.volume=i,prefs.volume==i,"",36)
		button(v,tx("Shadows","سایه‌ها")+"   /   "+(tx("On","روشن") if prefs.shadows else tx("Off","خاموش")),func()->void:prefs.shadows=not prefs.shadows)
		button(v,tx("Apply and return","اعمال و بازگشت"),func()->void:
			prefs.apply(get_window())
			page="menu",true)
	elif page=="confirm":
		label(v,tx("Replace save %d?","جایگزینی ذخیره %d؟")%pending,30,GOLD,true)
		label(v,tx("The old progress will be lost.","پیشرفت قبلی این جایگاه پاک می‌شود."),18)
		button(v,tx("Cancel","انصراف"),navigate.bind(back),true)
		button(v,tx("Replace","جایگزین کن"),choose.bind(pending))
	else:
		label(v,{"new":tx("New game","بازی جدید"),"load":tx("Load game","بارگذاری بازی"),"save":tx("Save as","ذخیره بازی")}[page],32,WHITE,true)
		if page=="new":
			var modes:=row(v)
			for i in 3: button(modes,difficulty_name(i),func()->void:difficulty=i,difficulty==i,"",38,16)
			label(v,[tx("Shorter runs, no faults","آموزش سریع‌تر، بدون خرابی"),tx("High load can slow training","فشار زیاد باعث کندی می‌شود"),tx("Long runs need extra cooling","آموزش طولانی با خرابی خنک‌کننده")][difficulty],16,GOLD)
		label(v,tx("Select an autosave slot","یک جایگاه برای ذخیره خودکار انتخاب کن"),17,FADE)
		for n in range(1,4):
			var saved_slot:=Business.new()
			var valid:=Save.read_into(saved_slot,path(n))
			var info:=tx("Empty","خالی") if not FileAccess.file_exists(path(n)) else tx("Unreadable","ناخوانا")
			if valid: info=tx("Level %d     •     %d sales     •     $%d","سطح %d     •     %d فروش     •     %d دلار")%[saved_slot.lab+1,saved_slot.sales,saved_slot.cash]
			var btn:=button(v,tx("Slot %d","جایگاه %d")%n+"\n"+info,choose.bind(n),session and n==save_id,"",88,18)
			if page=="load" and not valid:
				btn.disabled=true
				btn.modulate.a=.55
		button(v,tx("Back","بازگشت"),navigate.bind("menu"))
	if notice: label(v,notice,16,GOLD)

func languages(v:Control) -> void:
	var h:=row(v)
	for i in 2:
		button(h,["English","فارسی"][i],func()->void:
			prefs.fa=i==1
			if page=="menu": prefs.apply(get_window()),prefs.fa==(i==1))

func pause_game() -> void:
	persist()
	page="menu"

func header() -> void:
	var h:=row(panel(20,16,1240,70,12))
	var menu_key:=button(h,"",open_drawer,false,tx("Quick menu","دسترسی سریع"),44,17,false)
	menu_key.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	menu_key.custom_minimum_size.x=54
	for y in [15,22,29]:
		var bar:=ColorRect.new()
		bar.color=Color(WHITE)
		bar.position=Vector2(16,y)
		bar.size=Vector2(22,2)
		bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
		menu_key.add_child(bar)
	menu_key.name="QuickMenu"
	if page!="home":
		button(h,tx("Back","بازگشت") if page!="place" else tx("Cancel","لغو"),previous)
		button(h,tx("Home","خانه"),navigate.bind("home"))
	var info:=VBoxContainer.new()
	info.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	info.size_flags_stretch_ratio=4.6
	info.add_theme_constant_override("separation",0)
	h.add_child(info)
	var i:=b.story.current()
	var title:String=Campaign.TASKS[i][int(prefs.fa)] if i<24 else Campaign.CHAPTERS[5][int(prefs.fa)]
	var top:=label(info,("%02d   /   "%(i+1) if i<24 else "")+title,16,GREEN,true)
	top.clip_text=true
	var tip:=label(info,guide_text(),15,WHITE)
	tip.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	tip.tooltip_text=tip.text
	mission_button=button(h,mission_text(),navigate.bind("missions"),page=="missions","",44,16)
	mission_button.size_flags_stretch_ratio=1.35
	wallet=label(h,"$ %d"%b.cash,22,GREEN,true)
	wallet.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	if not saved_ok: save_label=button(h,save_text(),persist)

func guide_text() -> String:
	if not b.site.guide: return Campaign.CHAPTERS[b.story.chapter][int(prefs.fa)]
	if page=="bench": return tx("Balance power, cooling and compute.","مصرف برق و گرما را زیر سقف نگه دار.")
	if page=="place": return tx("Place the box on a highlighted spot.","جعبه را روی نقطهٔ روشن بگذار.")
	if page=="trace": return tx("Follow 1 to 6. Tap or drag.","از ۱ تا ۶ به ترتیب بکش یا کلیک کن.")
	if page=="wire": return tx("Match the letters on the left and right ports.","درگاه‌های هم‌نام دو طرف را به هم وصل کن.")
	if page=="terminal" and terminal_tab==1: return tx("Index the column just after WHERE.","کلمهٔ بعد از WHERE را برای ایندکس انتخاب کن.")
	if page=="chip" and b.hardware.designs.has(spec): return tx("Find this chip in your case and install it.","این طرح را در کیس پیدا و نصب کن.")
	if page=="rig" and not b.connected:
		var issue:=b.hardware.check(b.slots)
		return explain(issue) if issue else tx("Close the case and power on.","کیس را ببند و سیستم را روشن کن.")
	return Tutorial.next_step(b,prefs.fa)

func close_drawer() -> void:
	if not is_instance_valid(drawer): return
	save_label=null
	drawer.hide()
	drawer.queue_free()
	drawer=null
	world.picking=page in ["home","rig","chip","place"] and not (welcome and page=="home")

func open_drawer() -> void:
	if drawer: return
	world.picking=false
	drawer=Control.new()
	drawer.size=Vector2(1280,800)
	hud.add_child(drawer)
	var shade:=ColorRect.new()
	shade.color=Color("020916aa")
	shade.size=drawer.size
	drawer.add_child(shade)
	shade.gui_input.connect(func(event:InputEvent)->void:
		if event is InputEventMouseButton and event.pressed: close_drawer())
	var v:=panel(870 if prefs.fa else 20,16,390,716,24)
	v.get_parent().reparent(drawer,false)
	var h:=row(v)
	label(h,tx("Quick menu","دسترسی سریع"),22,GREEN,true)
	button(h,tx("Close","بستن"),close_drawer,false,"",40,16,false)
	line(v)
	button(v,tx("Supply","تجهیزات"),navigate.bind("market"))
	button(v,tx("CPU design","طراحی پردازنده"),navigate.bind("chip"))
	button(v,tx("Open case","باز کردن کیس"),navigate.bind("rig"))
	button(v,tx("Monitor","مانیتور"),navigate.bind("brief"))
	button(v,tx("Expansion","گسترش خانه"),expand_page)
	line(v)
	button(v,tx("Guide","راهنما"),func()->void:
		b.site.guide=true
		navigate("help"))
	button(v,tx("Hide tips","پنهان کردن نکته‌ها") if b.site.guide else tx("Show tips","نمایش نکته‌ها"),func()->void:b.site.guide=not b.site.guide)
	save_label=button(v,save_text(),persist,false,tx("Save now","ذخیره کن"))
	line(v)
	button(v,tx("Main menu","منوی اصلی"),pause_game)
	label(v,tx("Esc closes this panel.","با Esc به بازی برگرد."),16,FADE)

func previous() -> void:
	if page=="terminal" and terminal_tab!=0:
		open_tab(0)
		return
	if page=="place":
		carrying=-1
		page="home"
		journey.clear()
		return
	var dest:String=journey.pop_back() if journey else "home"
	if dest in ["trace","bench"]: dest="missions"
	if dest==page or dest=="place" or (dest in APPS+["terminal"] and not b.connected): dest="home"
	page=dest
	if dest=="brief": offer=b.offer

func home() -> void:
	hover=Label.new()
	hud.add_child(hover)
	hover.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hover.add_theme_font_override("font",heavy)
	hover.add_theme_font_size_override("font_size",17)
	hover.add_theme_color_override("font_color",Color(GREEN))
	var tag:=style("0a192ef0",9,GREEN)
	tag.content_margin_left=14
	tag.content_margin_right=14
	tag.content_margin_top=5
	tag.content_margin_bottom=5
	hover.add_theme_stylebox_override("normal",tag)
	hover.hide()
	if welcome and b.sales==0:
		introduction()
		return
	var guide:=b.site.guide and b.sales==0
	var v:=panel(69,638,1142,146,16)
	var h:=row(v)
	var available:=Tutorial.pickup(b)
	if guide:
		label(h,tx("FIRST DELIVERY    %d / 6","اولین فروش    %d از ۶")%(Tutorial.phase(b)+1),16,GREEN,true)
		label(h,Tutorial.objective(b,prefs.fa),19,WHITE,true).size_flags_stretch_ratio=2.5
	else:
		var summary:String=Campaign.CHAPTERS[b.story.chapter][int(prefs.fa)]+"    •    "+tx("%d sales","%d فروش")%b.sales
		if b.story.chapter<5: summary+=tx("    /    %d inbox sales left","    •    %d فروش عادی مانده")%b.story.orders_left(b)
		label(h,notice if notice else summary,17,GOLD if notice else WHITE).size_flags_stretch_ratio=3
	counter=label(h,"",15,FADE)
	counter.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	if guide:
		var progress:=row(v)
		for i in 6:
			var tick:=ColorRect.new()
			tick.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			tick.custom_minimum_size.y=5
			tick.color=Color(GREEN if i<=Tutorial.phase(b) else "2e4560")
			progress.add_child(tick)
	if not guide: line(v)
	h=row(v)
	if available>=0:
		button(h,tx("Pick up ","برداشتن ")+equipment(available),pick_up.bind(available),true)
	if not b.site.basic():
		button(h,tx("Order & install","خرید و نصب تجهیزات"),navigate.bind("market"),available<0 and Tutorial.phase(b)==0)

	else:
		button(h,tx("Monitor","مانیتور") if b.connected else tx("Power on","روشن کردن"),navigate.bind("brief"),available<0 and guide)
		button(h,tx("Open case","باز کردن کیس"),navigate.bind("rig"))
		button(h,tx("Cables","سیم‌کشی"),navigate.bind("wire"))
		if b.site.gui(): button(h,tx("Terminal","ترمینال"),navigate.bind("terminal"))
		if not guide and b.story.current()<24:
			button(h,tx("Next step","قدم بعدی"),continue_mission,true)
		elif not guide: button(h,tx("Expansion","گسترش خانه"),expand_page)
	if guide: button(h,tx("Hide tips","پنهان کردن نکته‌ها"),skip_guide)
	update_orders()

func introduction() -> void:
	var v:=panel(38,105,454,620,27)
	var illustration:=TextureRect.new()
	illustration.texture=preload("res://assets/greenhouse.svg")
	illustration.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	illustration.custom_minimum_size.y=108
	v.add_child(illustration)
	label(v,tx("NEW MESSAGE    /    01","پیام تازه    /    ۰۱"),16,GREEN,true)
	label(v,tx("A request from Nika","پیام نیکا از گلخانه"),30,WHITE,true)
	line(v)
	var story:=label(v,tx("I grow orchids for our neighborhood. How many will we sell next week? Build a computer and help me predict the orders.","من برای محله‌مان ارکیده پرورش می‌دهم. هفته بعد چند گلدان می‌فروشیم؟ یک رایانه بساز و کمکم کن سفارش‌ها را پیش‌بینی کنم."),19)
	story.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label(v,Tutorial.objective(b,prefs.fa),17,GOLD)
	button(v,tx("Show me the next step","قدم بعدی را نشان بده"),func()->void:
		welcome=false
		b.site.welcomed=true
		if not b.site.basic(): navigate("market")
		else: navigate("brief"),true)
	button(v,tx("Explore on my own","خودم ادامه می‌دهم"),skip_guide)
	label(v,tx("Your progress saves automatically.","پیشرفت بازی خودکار ذخیره می‌شود."),15,FADE)

func skip_guide() -> void:
	welcome=false
	b.site.welcomed=true
	b.site.guide=false

func pick_up(item:int) -> void:
	if not b.site.can_pick(item):
		notice=tx("Finish the desk first.","اول میز را نصب کن.")
		return
	carrying=item
	welcome=false
	page="place"

func drop_off(item:int,where:int) -> void:
	if page!="place" or item!=carrying or not b.site.put(item,where): return
	carrying=-1
	page="home"
	journey.clear()
	beep(840)
	notice=equipment(item)+"   •   "+tx("Installing","در حال نصب")
	refresh()

func placement_hud() -> void:
	var v:=panel(110,661,1060,119,16)
	var h:=row(v)
	held_title=label(h,tx("Holding   /   ","در دست تو   /   ")+equipment(carrying),21,GREEN,true)
	label(h,tx("Click a green dot to place it.","برای گذاشتن بسته روی یک نقطه سبز بزن."),19)
	button(h,tx("Put it back","برگرداندن بسته"),previous)
	label(v,tx("Cancel returns the unopened box. You only pay once.","با لغو، بسته به اتاق برمی‌گردد و دوباره پول نمی‌دهی."),16,FADE)

func names() -> Array:
	return ["مادربرد","پردازنده","گرافیک","رم","منبع تغذیه","خنک‌کننده"] if prefs.fa else Hardware.SLOTS

func task_name(index:int) -> String:
	return ["پیش‌بینی تقاضا","دسته‌بندی متن","تشخیص تصویر"][index] if prefs.fa else Training.TASKS[index]

func explain(issue:String) -> String:
	if not prefs.fa or issue.is_empty(): return issue
	var messages:={
		"Missing cables":"ابتدا سیم‌ها را وصل کن.",
		"Connect rack":"کابل شبکه رک را در بخش سیم‌کشی وصل کن.",
		"Install the PC":"اول تجهیزات اولیه را نصب کن.",
		"Missing prerequisite":"پیش‌نیاز این وسیله را نصب کن.",
		"Fill":"ابتدا هر شش قطعه را نصب کن.",
		"CPU":"سوکت مادربرد و پردازنده باید یکی باشد.",
		"Power":"توان برق کافی نیست. منبع تغذیه قوی‌تر نصب کن.",
		"Thermal":"گرما بیش از حد است. خنک‌کننده قوی‌تر نصب کن.",
		"Finish":"ابتدا نتیجه آموزش را تحویل بده یا حذف کن.",
		"Upgrade":"سیستم را ارتقا بده و دو فروش انجام بده.",
		"Complete":"اول یک مدل بفروش.",
		"Expand":"ابتدا مرکز داده را ارتقا بده.",
		"Keep":"برای آموزش باید حداقل %d دلار نگه داری."%b.reserve(),
		"Fit":"اول مادربرد با سوکت مناسب نصب کن.",
		"Insufficient RAM":"رم کافی نیست. مدل یا داده را کوچک‌تر کن.",
		"Insufficient":"موجودی کافی نیست. %d دلار برای آموزش کنار بگذار."%b.reserve(),
		"Reserve":"برای آموزش موفق باید %d دلار نگه داری."%b.reserve(),
		"Already":"این قطعه را داری.",
		"Deliver":"اول دو سفارش تحویل بده."}
	for k in messages:
		if issue.begins_with(k): return messages[k]
	return "شرایط انجام این کار فراهم نیست."

func brief(v:Control) -> void:
	label(v,tx("Client inbox","سفارش‌های مشتریان"),26,WHITE,true)
	if not b.active:
		if b.story.current() in Campaign.JOBS and b.sales>0:
			button(v,tx("Story contract","قرارداد داستانی"),navigate.bind("missions"),true,"",36,16)
		var reason:=b.story.gate(b,-1,prefs.fa)
		if reason:
			label(v,reason,18,GOLD).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			label(v,Tutorial.next_step(b,prefs.fa),17).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			button(v,tx("Continue mission","ادامهٔ مأموریت"),continue_mission,true)
			button(v,tx("Open case","باز کردن کیس"),navigate.bind("rig"))
			return
		if b.story.chapter<5 and b.sales>0: label(v,tx("Choose one offer this chapter.","از میان پیشنهادهای این فصل یکی را انتخاب کن."),15,GOLD)
		var h:=row(v)
		for i in (1 if b.sales==0 else 3):
			button(h,tx("Offer %d","پیشنهاد %d")%(i+1),func()->void:offer=i,offer==i)
	var j:=b.job() if b.active else b.contract(offer)
	if offer==2 and b.sales>=3:
		label(v,tx("Pro tier   /   Try 24 GB and a faster GPU","سطح حرفه‌ای   /   رم ۲۴ و گرافیک قوی‌تر پیشنهاد می‌شود"),16,GOLD)
	label(v,j.client,22,GREEN,true)
	label(v,task_name(j.task),20)
	var desc:=[tx("Predict next week's orders.","تعداد سفارش‌های هفته بعد را تخمین بزن."),tx("Route messages to the right team.","پیام‌ها را بر اساس موضوع به تیم درست بفرست."),tx("Detect flawed lenses from photos.","از روی عکس، لنزهای معیوب را پیدا کن.")]
	if b.active and b.story.special>=0:
		label(v,Campaign.TASKS[b.story.special][int(prefs.fa)],16,GOLD)
	else: label(v,desc[j.task],16,FADE)
	line(v)
	metric(v,tx("Minimum accuracy","حداقل دقت"),"%d%%"%j.target)
	metric(v,tx("Maximum latency","حداکثر زمان پاسخ"),tx("%d ms","%d میلی‌ثانیه")%j.limit)
	metric(v,tx("Revenue","مبلغ قرارداد"),"$%d"%j.reward,GREEN)
	line(v)
	if b.active:
		button(v,tx("Train model","آموزش مدل") if b.connected else tx("Open case","باز کردن کیس"),navigate.bind("train" if b.connected else "rig"),true)
		if b.result.is_empty(): button(v,tx("Return contract","بازگرداندن سفارش"),b.cancel)
	else:
		button(v,tx("Accept contract","پذیرش سفارش"),func()->void:
			notice=b.accept(offer,prefs.fa)
			if notice: return
			navigate("train" if b.connected else "rig"),true)


func designer(v:Control) -> void:
	label(v,tx("CPU workshop","کارگاه ساخت پردازنده"),26,WHITE,true)
	var p:=Hardware.design(spec)
	var fields:=[tx("Cores","تعداد هسته"),tx("Clock","فرکانس"),tx("Process","فناوری ساخت"),tx("Socket","سوکت")]
	var options:=[["4","8","12","16"],["2.4 GHz","3.2 GHz","4.0 GHz"],["14 nm","7 nm","5 nm"],["A","B"]]
	for i in 4:
		var h:=row(v)
		label(h,fields[i],16,FADE).custom_minimum_size.x=110
		for k in options[i].size():
			button(h,options[i][k],func()->void:spec[i]=k,spec[i]==k,"",43,16)
	line(v)
	metric(v,tx("Design","طرح"),p.title,GREEN)
	metric(v,tx("Compute units","توان پردازش"),str(p.compute))
	metric(v,tx("Power draw","مصرف برق"),"%d W"%p.watts)
	metric(v,tx("Heat","گرما"),str(p.heat))
	metric(v,tx("Design + fabrication","طراحی و ساخت"),"$20 + $%d"%p.price,GOLD)
	line(v)
	label(v,tx("More cores raise throughput. Higher clocks run hotter.","هسته بیشتر سرعت را بالا می‌برد. فرکانس بالا گرما می‌سازد."),16,FADE)
	label(v,tx("Smaller nodes save power. Socket B needs Birch.","فناوری ریزتر برق کمتری می‌خواهد. سوکت B نیاز به برد Birch دارد."),15,FADE)
	if b.hardware.designs.has(spec):
		button(v,tx("Find in case","نمایش در کیس"),show_design,true)
	else:
		button(v,tx("Fabricate for $%d","ساخت با %d دلار")%(p.price+20),func()->void:
			notice=explain(b.fabricate(spec))
			if notice.is_empty(): notice=tx("CPU built. Install it in the case.","پردازنده ساخته شد. آن را در کیس نصب کن."),true)
	button(v,tx("Open case","باز کردن کیس"),navigate.bind("rig"))

func show_design() -> void:
	if not b.site.ready(1):
		navigate("market")
		return
	page="rig"
	slot=1
	cpu_page=b.hardware.designs.find(spec)+1

func install(tier:int) -> void:
	notice=explain(b.fit(slot,tier))
	if notice.is_empty():
		cpu_page=0
		if b.slots.has(-1): slot=b.slots.find(-1)
		if slot==1 and b.hardware.designs: cpu_page=b.hardware.designs.size()

func details(i:int,p:Part) -> String:
	return [tx("Socket ","سوکت ")+p.bus,"%s  •  %d CU  •  %d W"%[p.bus,p.compute,p.watts],"%d CU  •  %d W"%[p.compute,p.watts],"%d GB"%p.memory,"%d W"%p.capacity,tx("%d heat","%d گرما")%p.capacity][i]

func hardware(v:Control) -> void:
	var t:=b.hardware.totals(b.slots)
	metric(v,tx("Inside the case","داخل کیس"),"%d / 6"%(6-b.slots.count(-1)),GREEN)
	for j in 2:
		var h:=row(v)
		for i in range(j*3,j*3+3):
			var part_name:=tx("Empty","خالی") if b.slots[i]<0 else b.hardware.part(i,b.slots[i]).title
			button(h,names()[i]+"\n"+part_name,func()->void:
				slot=i
				cpu_page=0,i==slot,"",60,15)
	metric(v,tx("Power","مصرف برق"),"%d / %d W"%[t.watts,t.power],GOLD if t.watts>t.power else GREEN)
	metric(v,tx("Heat","گرما"),"%d / %d"%[t.heat,t.cooling],GOLD if t.heat>t.cooling else GREEN)
	var goal:int=b.story.minimum(b,b.story.current() if b.story.current() in Campaign.JOBS else -1)[0]
	metric(v,tx("Compute / target","توان پردازش و هدف"),"%d / %d CU"%[t.compute,goal],GREEN if t.compute>=goal else GOLD)
	line(v)
	label(v,tx("Install   /   ","نصب   /   ")+names()[slot],19,WHITE,true)
	if slot==1 and b.hardware.designs:
		var h:=row(v)
		var count:=b.hardware.designs.size()+1
		button(h,tx("Prev","قبلی"),func()->void:cpu_page=posmod(cpu_page-1,count))
		label(h,tx("Stock","آماده") if cpu_page==0 else tx("Design %d","طرح %d")%cpu_page,16,GOLD).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		button(h,tx("Next","بعدی"),func()->void:cpu_page=(cpu_page+1)%count)
	var tiers:=[0]
	if b.sales: tiers.append(1)
	if slot==2 and b.lab: tiers.append_array([2,3])
	if slot==1 and cpu_page>0: tiers=[cpu_page+3]
	if slot==1 and cpu_page==0 and b.lab: tiers.append_array([2,3])
	for tier in tiers:
		var p:=b.hardware.part(slot,tier)
		var price:=tx("Owned","موجود") if slot+6*tier in b.owned else "$%d"%p.price
		button(v,p.title+"    /    "+details(slot,p)+"    •    "+price,install.bind(tier),false,tx("Heat %d","گرما %d")%p.heat,38,15)
	if slot==1 and cpu_page>0:
		var p:=b.hardware.part(1,cpu_page+3)
		metric(v,tx("Required socket","سوکت مورد نیاز"),p.bus)
		metric(v,tx("Heat","گرمای پردازنده"),str(p.heat))
	if not b.sales: label(v,tx("Better parts unlock after your first sale.","بعد از اولین فروش، قطعات بهتر در دسترس‌اند."),15,FADE)
	button(v,tx("Close and power on","بستن کیس و روشن کردن"),power,true)

func store(v:Control) -> void:
	label(v,tx("Hardware store","فروشگاه قطعات"),25,WHITE,true)
	if not b.story.done(3):
		label(v,tx("Upgrade the PC and complete two sales.","سیستم را ارتقا بده و دو سفارش تحویل بده."),17,GOLD)
		button(v,tx("View missions","مشاهدهٔ مأموریت‌ها"),navigate.bind("missions"),true)
		return
	label(v,tx("Purchases go to the case inventory.","قطعه خریداری‌شده را در کیس نصب کن."),16,FADE)
	for i in 6:
		var p:=b.hardware.part(i,1)
		var price:=tx("Owned","موجود") if b.owned.has(i+6) else "$%d"%p.price
		button(v,names()[i]+"   /   "+p.title+"   •   "+details(i,p)+"    "+price,func()->void:
			notice=explain(b.buy(i))
			if not notice: notice=tx("Added to your collection.","به فهرست قطعات اضافه شد."),false,"",44,16)
	label(v,tx("Keep $%d for training.","برای آموزش %d دلار کنار بگذار.")%b.reserve(),16,GOLD)
	button(v,tx("Install in case","نصب در کیس"),navigate.bind("rig"),true)
	button(v,tx("Design a CPU","طراحی پردازنده"),navigate.bind("chip"))

func lab(v:Control) -> void:
	label(v,tx("Data center","مرکز داده"),26,WHITE,true)
	metric(v,tx("Training multiplier","سرعت آموزش"),"%.2f×"%b.multiplier(),GREEN)
	metric(v,tx("Installed servers","سرورهای نصب‌شده"),"%d / %d"%[b.servers,b.site.racks()*2])
	metric(v,tx("Hosting income to date","کل درآمد میزبانی"),"$%d"%b.earnings)
	server_timer=label(v,"",16,GOLD)
	button(v,tx("Expand room and buy racks","گسترش خانه و خرید رک"),expand_page,true)
	if not b.site.linked(): button(v,tx("Connect network","اتصال شبکه"),navigate.bind("wire"))
	button(v,tx("Buy rental server   /   $250","خرید سرور اجاره‌ای   /   ۲۵۰ دلار"),func()->void:notice=explain(b.add_server()))
	if b.servers:
		var allocation:=row(v)
		label(allocation,tx("Training servers","سرورهای آموزش"),16,FADE)
		for i in b.servers+1:
			button(allocation,str(i),func()->void:b.workers=i,b.workers==i,"",36,15)
		label(v,tx("Each worker adds 0.75× speed instead of $12 rent.","هر سرور آموزش، به‌جای اجاره ۱۲ دلاری، سرعت را ۰٫۷۵ بالا می‌برد."),15,FADE)
	else: label(v,tx("Hosting pays $12 per server every 20 seconds.","هر سرور در هر ۲۰ ثانیه بازی، ۱۲ دلار درآمد دارد."),16,FADE)
	line(v)
	label(v,tx("Studio lighting","نور اتاق"),18)
	var h:=row(v)
	for i in 3:
		button(h,[tx("Mint","نعنایی"),tx("Amber","کهربایی"),tx("Violet","بنفش")][i],func()->void:b.light=i,b.light==i)
	if b.lab and (b.site.linked() or not b.servers): button(v,tx("Toggle plants","نمایش یا حذف گیاهان"),func()->void:b.decor=not b.decor)
	button(v,tx("Client inbox","سفارش‌های مشتریان"),navigate.bind("brief"))

func curve(v:Control) -> void:
	metric(v,tx("Accuracy by epoch","دقت در هر دور"),tx("Target %d%%","هدف %d%%")%b.job().target,GOLD)
	var chart:=LearningCurve.new()
	chart.setup(b)
	v.add_child(chart)
	label(v,tx("Grey is projected. A falling line means overfitting.","خاکستری پیش‌بینی است. افت خط یعنی بیش‌برازش."),15,FADE)

func train(v:Control) -> void:
	var j:=b.job()
	label(v,tx("Training   /   ","آموزش   /   ")+task_name(j.task),22,WHITE,true)
	if not b.active or not b.connected:
		label(v,tx("Connect your rig first.","ابتدا برق و خنک‌کننده را وصل کن.") if b.active else tx("Choose a client first.","ابتدا یک سفارش بپذیر."),18)
		button(v,tx("Open case","باز کردن کیس") if b.active else tx("View jobs","مشاهده سفارش‌ها"),navigate.bind("rig" if b.active else "brief"),true)
		return
	var r:=b.forecast() if b.result.is_empty() else b.result
	if b.result.is_empty():
		var graph:=panel(27,410,525,252,19)
		curve(graph)
		var fields:=[tx("Records","تعداد نمونه"),tx("Quality","کیفیت داده"),tx("Model","اندازه مدل"),tx("Epochs","دور آموزش")]
		var options:=[["10k","20k","30k"],[tx("Raw","خام"),tx("Clean","پاک"),tx("Curated","منتخب")],[tx("Micro","کوچک"),tx("Base","متوسط"),tx("Large","بزرگ")],["2","4","6","8"]]
		for i in 4:
			var h:=row(v)
			label(h,fields[i],16,FADE).custom_minimum_size.x=102
			for k in options[i].size():
				var value:int=k if i<3 else 2*(k+1)
				button(h,options[i][k],func()->void:b.cfg[i]=value,b.cfg[i]==value,"",38,16)
		var ram:int=b.hardware.totals(b.slots).memory
		metric(v,tx("Memory","حافظه"),"%d / %d GB"%[r.memory,ram],GOLD if r.memory>ram else WHITE)
		metric(v,tx("Time at 1×","زمان در سرعت عادی"),tx("%d s","%d ثانیه")%ceili(r.duration/b.multiplier()))
		if b.failure(prefs.fa): label(v,b.failure(prefs.fa),15,GOLD).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		line(v)
	elif b.remaining>0:
		timer=label(v,"",23,GREEN)
		meter=ProgressBar.new()
		meter.custom_minimum_size.y=32
		meter.add_theme_stylebox_override("fill",style("188f80"))
		v.add_child(meter)
		curve(v)
		stop_button=button(v,"",func()->void:b.stop_early(),false,"",36,16)
		stop_button.disabled=true
		label(v,tx("Stop at an even epoch. The run cost is already paid.","توقف در دور زوج ممکن است. هزینهٔ اجرا برنمی‌گردد."),15,FADE)
		cooling(v)
		button(v,tx("Manage servers","مدیریت سرورها"),navigate.bind("lab"))
		return
	else:
		label(v,tx("Ready to ship","آماده تحویل") if r.pass else tx("Targets missed","هدف‌ها تأمین نشد"),24,GREEN if r.pass else GOLD)
	metric(v,tx("Accuracy / minimum","دقت و حداقل هدف"),"%d%%   /   %d%%"%[r.accuracy,j.target],GREEN if r.accuracy>=j.target else GOLD)
	metric(v,tx("Latency / maximum","زمان پاسخ و حداکثر مجاز"),"%d   /   %d ms"%[r.latency,j.limit],GREEN if r.latency<=j.limit else GOLD)
	metric(v,tx("Power + data","برق و داده"),"$%d + $%d"%[r.cost-b.cfg[1]*12,b.cfg[1]*12])
	metric(v,tx("Expected profit","سود این آموزش"),"$%d"%((j.reward if r.pass else 0)-r.cost))
	if not b.result:
		var lock:=b.story.gate(b,b.story.special,prefs.fa)
		if lock:
			button(v,tx("Upgrade hardware","ارتقای سخت‌افزار"),navigate.bind("rig"),true)
			return
		button(v,tx("Start training   /   $%d","شروع آموزش   /   %d دلار")%r.cost,func()->void:notice=explain(b.start()),true)
	elif r.pass and b.story.special==23 and b.workers<2:
		label(v,b.story.requirement(b,prefs.fa),16,GOLD)
		button(v,tx("Manage servers","مدیریت سرورها"),navigate.bind("lab"),true)
	elif r.pass:
		button(v,tx("Deliver model   +$%d","تحویل مدل و دریافت %d دلار")%j.reward,func()->void:
			if b.sell():
				b.story.update(b)
				navigate("missions")
				notice=tx("Delivered!  +$%d","سفارش تحویل شد. درآمد %d دلار")%j.reward,true)
	else:
		label(v,b.failure(prefs.fa),16,GOLD).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		button(v,tx("Discard and retune","حذف نتیجه و تنظیم دوباره"),func()->void:b.result={},true)

func _process(delta:float) -> void:
	if drawer: return
	if page=="bench" and bench and bench.tick(delta):
		var objective:=b.story.current()
		bench=null
		if objective in [8,23] and b.begin_story(objective):
			beep(980)
			page="train"
			notice=tx("Test passed! Tune the model.","آزمون موفق بود! مدل را تنظیم کن.")
		else: navigate("missions")
		refresh()
		return
	if not session or page in MENUS: return
	var changes:=b.progress(delta)
	if changes:
		beep(880)
		notice=equipment(changes.back())+("  •  "+(tx("Delivered","تحویل شد") if b.site.state[changes.back()]==Site.BOXED else tx("Installed","نصب شد")))
		if page=="wire":
			persist()
		else: refresh()
	update_orders()
	if terminal_status: status_line()
	if page=="home" and not welcome:
		var mouse:=get_viewport().get_mouse_position()
		var hit:=world.point_at(mouse) if mouse.y>90 and mouse.y<656 else ""
		var parcel_id:=world.package_at(mouse) if mouse.y>90 and mouse.y<630 else -1
		hover.visible=not hit.is_empty() or parcel_id>=0
		if hover.visible:
			hover.text=equipment(parcel_id) if parcel_id>=0 else {"brief":tx("Monitor","مانیتور"),"lab":tx("Data center","مرکز داده"),"wire":tx("Network","شبکه"),"rig":tx("Open case","باز کردن کیس")}[hit]
			hover.position=Vector2(minf(1110,mouse.x+16),mouse.y-40)
	var paid:=b.host(delta)
	if paid and wallet: wallet.text="$ %d"%b.cash
	if server_timer:
		server_timer.text=tx("Next payout in %d s   /   $%d","پرداخت بعدی تا %d ثانیه دیگر   /   %d دلار")%[ceili(20-b.income_clock),(b.servers-b.workers)*12] if b.servers else tx("No active servers","سرور فعالی نداری")
		if b.rental_left()==0: server_timer.text=tx("Rental budget spent. Continue the story.","سهم اجاره تمام شد. داستان را ادامه بده.")
	last_save+=delta
	if paid or last_save>=15 or (last_save>=1 and (b.servers or b.remaining>0 or Site.SHIPPING in b.site.state or Site.BUILDING in b.site.state)):
		persist()
		last_save=0
	if b.remaining<=0: return
	var fault:=b.stressed()
	b.advance(delta*b.clock_rate())
	if fault!=b.stressed() and b.remaining>0:
		beep(230)
		if page in ["terminal","train"]: refresh()
		if mission_button: mission_button.text=mission_text()
	if stop_button:
		var epoch:=b.epochs_done()
		stop_button.disabled=epoch<2
		stop_button.text=tx("Stop at epoch %d","پایان در دور %d")%(epoch-epoch%2) if epoch>=2 else tx("First checkpoint at epoch 2","اولین توقف پس از دور دوم")
	if meter:
		timer.text=tx("Training   /   %d s left","در حال آموزش   /   %d ثانیه مانده")%ceili(b.remaining/(b.clock_rate()))
		meter.value=100*(1-b.remaining/b.result.duration)
	if b.remaining==0:
		if page=="trace": page="train" if b.site.gui() else "terminal"
		beep(990)
		notice="" if page=="terminal" else tx("Training finished. Open your monitor.","آموزش تمام شد. مانیتور را باز کن.")
		refresh()

func _notification(what:int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		music.stop()
		persist()

func _unhandled_key_input(e:InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo: return
	if drawer:
		if e.keycode==KEY_ESCAPE: close_drawer()
		return
	if page=="terminal" and e.keycode not in [KEY_ESCAPE,KEY_F11]: return
	if e.keycode==KEY_F11:
		prefs.full=not prefs.full
		prefs.apply(get_window())
		refresh()
	elif e.keycode==KEY_ESCAPE:
		if page=="settings":
			prefs=Preferences.new()
			set_music()
		if page=="home":
			open_drawer()
			return
		if page=="menu" and session: go("home")
		elif page in MENUS or page=="home": go("menu")
		else:
			previous()
			refresh()
	elif page not in MENUS and e.keycode>=KEY_1 and e.keycode<=KEY_4:
		go(APPS[e.keycode-KEY_1])

func equipment(i:int) -> String:
	var en:=["Desk","PC kit • 6 parts","Monitor","Wi-Fi router","Room extension","Rack A","Pro PC • desktop","Second room","Rack B"]
	var fa:=["میز","کیس با شش قطعه","مانیتور","مودم وای‌فای","گسترش خانه","رک اول","سیستم پیشرفته و دسکتاپ","اتاق دوم","رک دوم"]
	return fa[i] if prefs.fa else en[i]

func route_hint() -> String:
	if b.site.state[0]==Site.BUILDING: return tx("Desk under construction. Install the PC and display next.","میز در حال ساخت است. پس از آن کیس و مانیتور را نصب کن.")
	if not b.site.ready(0): return Tutorial.objective(b,prefs.fa)
	if not b.site.basic(): return tx("Install the PC and monitor once the packages arrive.","پس از تحویل، کیس و مانیتور را روی میز نصب کن.")
	if not b.connected: return tx("Power on to check the cables.","سیستم را روشن کن تا اتصال سیم‌ها بررسی شود.")
	if b.site.ready(3) and not b.site.network(): return tx("Connect Wi-Fi in Cables.","از بخش سیم‌کشی مودم را وصل کن.")
	if not b.site.gui(): return tx("Use the terminal for jobs. The Pro PC unlocks desktop apps.","در ترمینال سفارش بگیر. سیستم پیشرفته محیط گرافیکی را باز می‌کند.")
	if b.site.racks() and not b.site.linked(): return tx("Connect the rack to LAN.","کابل شبکه رک را وصل کن.")
	return Tutorial.hint(b,prefs.fa)

func expand_page() -> void:
	navigate("market")
	order_page=1

func market(v:Control) -> void:
	label(v,tx("Supply depot","خرید و نصب تجهیزات"),25,WHITE,true)
	var tabs:=row(v)
	for i in 2:
		button(tabs,[tx("Essentials","وسایل اولیه"),tx("Expansion","گسترش خانه")][i],func()->void:order_page=i,order_page==i)
	line(v)
	var items:=[0,1,2,3] if order_page==0 else [6,4,5,7,8]
	for i in items:
		var h:=row(v)
		label(h,equipment(i),16,WHITE,true).custom_minimum_size.x=204
		build_buttons[i]=button(h,"",supply.bind(i),b.site.state[i]==Site.BOXED,"",48,16)
	update_orders()
	line(v)
	if order_page==0:
		if b.site.state.slice(0,3)==[0,0,0]:
			button(v,tx("Starter kit   /   $440","میز، کیس و مانیتور   /   ۴۴۰ دلار"),starter,true)
		label(v,tx("Click a delivered box, then choose a green spot.","وقتی بسته رسید، آن را بردار و روی نقطه سبز بزن."),16,FADE)
		button(v,tx("View room","دیدن اتاق"),navigate.bind("home"))
	else:
		label(v,tx("Pro adds 24 GB, a desktop and +0.5× training speed.","سیستم پیشرفته رم ۲۴، دسکتاپ و نیم واحد سرعت اضافه می‌کند."),15,FADE)
		label(v,tx("Racks need a room extension and Wi-Fi. Wire the LAN port.","رک به فضای بیشتر و وای‌فای نیاز دارد. کابل شبکه را هم وصل کن."),15,FADE)
	metric(v,tx("Reserved for essentials","بودجه ضروری"),"$%d"%b.reserve(),GOLD)
	if b.site.basic() and order_page==1: button(v,tx("Monitor","مانیتور") if b.connected else tx("Power on","روشن کردن"),navigate.bind("brief"),true)

func starter() -> void:
	for i in 3:
		if b.site.state[i]==Site.NONE: b.order(i)
	welcome=false
	b.site.welcomed=true
	navigate("home")

func supply(i:int) -> void:
	match b.site.state[i]:
		Site.NONE:
			if not b.site.allowed(i):
				notice={4:tx("Install the basics first.","وسایل اولیه را نصب کن."),5:tx("Expand the room and install Wi-Fi.","خانه را بزرگ کن و مودم نصب کن."),6:tx("Set up the first PC first.","ابتدا سیستم اولیه را نصب کن."),7:tx("Install rack A first.","اول رک اول را نصب کن."),8:tx("Build the second room.","اتاق دوم را بساز.")}.get(i,"")
			else: notice=explain(b.order(i))
		Site.BOXED:
			pick_up(i)
		Site.READY:
			if i==3 or i in [5,8]: navigate("wire")
			elif i==1: navigate("rig")
			elif i in [2,6]: navigate("brief")
			else: navigate("home")

func update_orders() -> void:
	var queue:=[]
	for i in 9:
		var status:=""
		match b.site.state[i]:
			Site.NONE:
				status=(tx("Build","ساخت") if Site.DELIVERY[i]==0 else tx("Buy","خرید"))+"   $%d   •   %ds"%[Site.PRICES[i],maxi(Site.DELIVERY[i],1) if Site.DELIVERY[i] else Site.BUILD[i]]
			Site.SHIPPING: status=tx("Delivery  %ds","تحویل تا %d ثانیه")%ceili(b.site.times[i])
			Site.BOXED: status=tx("Pick up","برداشتن بسته") if b.site.can_pick(i) else tx("Needs desk","اول میز")
			Site.BUILDING: status=tx("Building  %ds","ساخت تا %d ثانیه")%ceili(b.site.times[i])
			Site.READY: status=tx("Installed","نصب شده")
		if build_buttons.has(i):
			build_buttons[i].text=status
			build_buttons[i].disabled=b.site.state[i] in [Site.SHIPPING,Site.BUILDING]
		if b.site.state[i] in [Site.SHIPPING,Site.BUILDING,Site.BOXED]:
			queue.append(equipment(i)+"  /  "+status)
	if counter:
		counter.text=tx("Autosave on","ذخیره خودکار فعال") if queue.is_empty() else queue[0]+("   +%d"%(queue.size()-1) if queue.size()>1 else "")

func power() -> void:
	if not b.site.basic():
		navigate("market")
		notice=route_hint()
		return
	var issue:=b.plug()
	if issue=="Missing cables.":
		page="wire"
		notice=tx("No signal. Connect both power leads and HDMI.","سیگنال نداریم. برق کیس، برق مانیتور و کابل تصویر را وصل کن.")
	elif issue:
		page="rig"
		notice=explain(issue)
	else:
		page="brief" if b.site.gui() else "terminal"
		offer=b.offer

func wiring() -> void:
	var v:=panel(135,111,1010,651,30,"0c182bf9")
	var h:=row(v)
	label(h,tx("Connection panel","پنل اتصال کابل‌ها"),24,WHITE,true)
	wire_status=label(h,"",18,GREEN)
	label(v,tx("Drag or click from the left to the matching code on the right.","از سمت چپ کابل را تا کد یکسان در سمت راست بکش یا روی هر دو سر کلیک کن."),16,FADE)
	bay=PatchBay.new()
	bay.site=b.site
	bay.fa=prefs.fa
	bay.custom_minimum_size=Vector2(950,420)
	v.add_child(bay)
	bay.feedback.connect(wire_feedback)
	h=row(v)
	button(h,tx("Power on","روشن کردن"),power,true)
	button(h,tx("Buy equipment","خرید تجهیزات"),navigate.bind("market"))
	wire_status.text=notice if notice else tx("Match the ports","سوکت‌ها را جفت کن")
	wire_status.add_theme_font_size_override("font_size",15)

func wire_feedback(ok:bool) -> void:
	beep(900 if ok else 160)
	if ok:
		persist()
		wire_status.text=tx("Connected. %d cables fitted.","وصل شد. تعداد کابل‌ها %d")%b.site.cables.count(true)
		if b.site.cables.slice(0,3).count(true)==3:
			wire_status.text=tx("Ready! Press Power on.","آماده است! روشن کردن را بزن.")
	else: wire_status.text=tx("Wrong port. Match the codes.","سوکت اشتباه است. کدها را بررسی کن.")
	wire_status.add_theme_color_override("font_color",Color(GREEN if ok else GOLD))

func mono_button(v:Control,title:String,cmd:String) -> void:
	var key:=button(v,title,run_cmd.bind(cmd),false,cmd,37,16)
	key.add_theme_stylebox_override("normal",style("191b1d",5,"45484a"))
	key.add_theme_stylebox_override("hover",style("414345",5,"ffffff"))
	key.add_theme_color_override("font_color",Color.WHITE)

func open_tab(tab:int) -> void:
	terminal_tab=tab
	receipt=0
	show_db=tab==1
	notice=""

func terminal() -> void:
	var v:=panel(128,109,1024,662,32,"0d1015ff")
	v.add_theme_constant_override("separation",12)
	var top:=row(v)
	top.layout_direction=Control.LAYOUT_DIRECTION_LTR
	label(top,"FORGE OS    /    01",20,"ffffff",true).add_theme_font_override("font",mono)
	label(top,"WLAN    •    ONLINE" if b.site.network() else "LOCAL    /    OFFLINE",16,"c5cdd7").horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	TerminalView.new().render(self,v)

func shell(v:Control) -> void:
	v.layout_direction=Control.LAYOUT_DIRECTION_LTR
	terminal_status=label(v,"",17,"dddddd")
	output=label(v,"",18,"ffffff")
	for l in [terminal_status,output]:
		l.add_theme_font_override("font",mono)
		l.text_direction=Control.TEXT_DIRECTION_LTR
		l.clip_text=true
	output.custom_minimum_size.y=156
	output.max_lines_visible=5
	output.text=log_text if log_text else "Silicon Forge  [virtual shell]\n$ help\njobs   accept 1   tune   train   sell   db   shop   status\n"+tx("Enter a command or use the keys below.","یک فرمان بنویس یا از دکمه‌های پایین استفاده کن.")
	var command_bar:=row(v)
	label(command_bar,"forge@home:~$",19,"ffffff").size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	prompt=LineEdit.new()
	prompt.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	prompt.max_length=80
	prompt.placeholder_text="help"
	prompt.text=console_line
	prompt.caret_column=prompt.text.length()
	prompt.add_theme_font_override("font",mono)
	prompt.add_theme_font_size_override("font_size",18)
	prompt.add_theme_stylebox_override("normal",style("111214",3))
	prompt.add_theme_stylebox_override("focus",style("151618",3,"747474"))
	command_bar.add_child(prompt)
	prompt.text_submitted.connect(func(cmd:String)->void:
		run_cmd(cmd)
		refresh())
	prompt.grab_focus()
	mono_button(command_bar,"Enter","submit")
	label(v,tx("Use Client work to play without typing.","برای بازی بدون تایپ، سفارش‌ها را انتخاب کن."),17,FADE)
	var h:=row(v)
	for command in ["help","jobs","status","db","clear"]:
		mono_button(h,command,command)
	status_line()

func status_line() -> void:
	if terminal_tab==1 and b.site.network():
		if b.database_left()==0:
			terminal_status.text=tx("No paid queries left. Continue the story.","درخواست پولی دیگری نمانده. داستان را ادامه بده.")
			return
		terminal_status.text=tx("Next request in %ds","تا درخواست بعدی %d ثانیه")%ceili(b.site.db_wait) if b.site.db_wait>0 else tx("Ready","آماده")
		return
	if show_db and b.site.network():
		terminal_status.text="DB   /   %d JOBS     NEXT %ds     $%d"%[b.site.db_jobs,ceili(b.site.db_wait),b.cash]
		return
	if not b.active:
		terminal_status.text="IDLE    /    jobs     /    $%d"%b.cash
		return
	var j:=b.job()
	var r:=b.forecast() if not b.result else b.result
	var info:="ESTIMATE" if not b.result else ("READY" if r.pass else "FAILED")
	if b.remaining>0: info="RUN %ds"%ceili(b.remaining/(b.clock_rate()))
	terminal_status.text="%s  |  %s  |  ACC %d%% >= %d%%    LAT %d <= %d ms    -$%d   +$%d"%[j.client,info,r.accuracy,j.target,r.latency,j.limit,r.cost,j.reward]

func run_cmd(raw:String) -> void:
	var cmd:String=prompt.text if raw=="submit" and prompt else raw
	cmd=cmd.strip_edges().to_lower()
	if prompt: prompt.clear()
	console_line=""
	if not cmd: return
	if cmd=="shop":
		navigate("market")
		return
	if cmd=="upgrade":
		expand_page()
		return
	if cmd=="desktop" and b.site.gui():
		navigate("brief")
		return
	show_db=cmd=="db" or cmd.begins_with("index ")
	var old_cash:=b.cash
	var was_active:=b.active
	var old_offer:=b.offer
	var old_jobs:=b.site.db_jobs
	var response:=ForgeConsole.run(b,cmd,prefs.fa)
	if cmd=="sell" and was_active and not b.active:
		receipt=b.cash-old_cash
		nika=old_offer==0
	elif cmd=="train" and not b.result: notice=response
	elif cmd.begins_with("index "):
		if b.site.db_jobs>old_jobs:
			var hit:=OrderDatabase.execute(old_jobs,cmd.split(" ",false)[1])
			notice=tx("Rows checked   %d → %d     +$%d","ردیف بررسی‌شده از %d به %d رسید   •   %d دلار")%[hit.scanned,hit.matches,b.cash-old_cash]
		elif b.database_left()==0: notice=tx("No paid queries left this chapter.","درخواست پولی این فصل تمام شد.")
		elif b.site.db_wait>0: notice=tx("Wait for the next request.","صبر کن تا درخواست بعدی برسد.")
		else: notice=tx("Try the word after WHERE.","کلمه بعد از WHERE را امتحان کن.")
	if cmd.begins_with("index ") and b.site.network(): response+="\n"+ForgeConsole.run(b,"db",prefs.fa)
	log_text="$ "+cmd+"\n"+response if cmd!="clear" else ""

func help_panel(v:Control) -> void:
	label(v,tx("Your next step","قدم بعدی تو"),26,WHITE,true)
	label(v,Tutorial.next_step(b,prefs.fa),17,GREEN).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	button(v,tx("Continue mission","ادامهٔ مأموریت"),continue_mission,true)
	var tasks:=[
		[tx("Earn money","کسب درآمد"),tx("Take a job, train and deliver your model.","یک سفارش بگیر، آموزش بده و مدل را بفروش."),"brief"],
		[tx("Expand the lab","گسترش خانه"),tx("Buy a Pro PC or build another room.","سیستم پیشرفته بخر یا فضای خانه را بیشتر کن."),"market"],
		[tx("Connect a device","اتصال دستگاه"),tx("Match the labels on both ends of a cable.","دو سر کابل را با کد یکسان به هم وصل کن."),"wire"],
		[tx("Design a processor","طراحی پردازنده"),tx("Start with socket A for the original board.","برای مادربرد اولیه از سوکت A استفاده کن."),"chip"]]
	for task in tasks:
		label(v,task[1],17,FADE)
		button(v,task[0],navigate.bind(task[2]) if task[2]!="market" else expand_page)
	line(v)
	label(v,tx("Your game saves automatically.","بازی به‌صورت خودکار ذخیره می‌شود."),16,GREEN)
	button(v,tx("Go home","بازگشت به خانه"),navigate.bind("home"))

func set_music() -> void:
	music.volume_db=linear_to_db(maxf(.00001,prefs.music*.007))
	music.stream_paused=prefs.music==0

func difficulty_name(i:int) -> String:
	return [tx("Easy","آسان"),tx("Normal","معمولی"),tx("Expert","حرفه‌ای")][i]

func mission_text() -> String:
	if b.stressed(): return tx("! Missions","! مأموریت‌ها")
	if b.story.chapter==5: return tx("#1 Sandbox","بازی آزاد")
	var ch:=b.story.chapter
	return tx("Chapter %d  •  Log","فصل %d  •  مأموریت")%(ch+1)

func mission_log() -> void:
	var c:=b.story
	var lang:=int(prefs.fa)
	var ch:=clampi(chapter_view,0,5)
	var left:=panel(55,124,439,606,28)
	var right:=panel(514,106,710,674,26)
	right.add_theme_constant_override("separation",7)
	label(left,tx("Your story","داستان تو"),29,WHITE,true)
	metric(left,difficulty_name(c.difficulty),tx("%d sales","%d فروش")%b.sales,GREEN)
	if c.chapter>=4:
		metric(left,tx("Market rank","رتبهٔ بازار"),"#%d"%(1 if c.chapter==5 else 25-c.current()),GOLD)
	line(left)
	for i in 6:
		var status:=tx("Locked","قفل") if i>c.chapter else (tx("Done","کامل") if i<c.chapter else tx("Active","فعال"))
		button(left,"%02d   /   %s     •     %s"%[i+1,Campaign.CHAPTERS[i][lang],status],func()->void:chapter_view=i,i==ch,"",48,16)
	if b.remaining>0 and not b.result.get("fixed",false):
		button(left,tx("Cool down the rig","خنک کردن سیستم"),navigate.bind("trace"),true)
	elif b.remaining==0 and b.can_repair():
		button(left,tx("Repair a circuit   +$45","تعمیر مدار   ۴۵ دلار"),navigate.bind("trace"),true)
	label(right,Campaign.CHAPTERS[ch][lang],29,GREEN,true)
	var letter:=label(right,Campaign.MESSAGES[ch][lang] if ch<=c.chapter else tx("Complete the previous chapter to open this message.","برای دیدن پیام، فصل قبلی را تمام کن."),18)
	letter.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	line(right)
	var next:=c.current()
	if ch==5 and c.chapter==5:
		label(right,tx("Market rank    #1     /     24 of 24","رتبهٔ اول بازار     •     ۲۴ از ۲۴"),25,GOLD,true)
		button(right,tx("Continue in Sandbox","ادامه در بازی آزاد"),navigate.bind("home"),true)
		button(right,tx("Find more contracts","سفارش‌های تازه"),navigate.bind("brief"))
		return
	if ch<5:
		for i in range(Campaign.START[ch],Campaign.START[ch+1]):
			var done:=c.done(i) and ch<=c.chapter
			var status:=tx("Done","کامل") if done else (tx("Active","فعال") if i==next else tx("Locked","قفل"))
			metric(right,Campaign.TASKS[i][lang],status,GREEN if done else (GOLD if i==next else FADE))
	line(right)
	metric(right,tx("Chapter reward","پاداش فصل"),Campaign.REWARDS[ch][lang],GOLD)
	if ch==c.chapter and next<24:
		label(right,Tutorial.next_step(b,prefs.fa),16,GREEN,true).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		if next in Campaign.JOBS:
			var j:Array=Campaign.JOBS[next]
			metric(right,str(j[0]),"%d%%   /   %d ms    •   $%d"%[j[2],j[3],j[4]],GREEN)
			var need:=c.minimum(b,next)
			var stats:=b.hardware.totals(b.slots)
			metric(right,tx("Compute and memory","توان و حافظه"),"%d / %d CU    •    %d / %d GB"%[stats.compute,need[0],stats.memory,need[1]],GOLD if c.gate(b,next,false) else GREEN)
		var cta:=tx("Continue mission","ادامهٔ مأموریت")
		if next in Campaign.JOBS and not b.active:
			if c.gate(b,next,false): cta=tx("Upgrade the rig","ارتقای سیستم")
			elif next in [8,23]: cta=tx("Start load test","شروع آزمون زیر بار")
		button(right,cta,continue_mission,true)
		if next==3 and not b.site.gui(): button(right,tx("See second job requirements","شرایط سفارش دوم"),navigate.bind("brief"))
		if next==20: button(right,tx("Install in case","نصب در کیس"),navigate.bind("rig"))
		if next==7: button(right,tx("Connect WAN","اتصال WAN"),navigate.bind("wire"))
	else: button(right,tx("Current chapter","فصل فعال"),func()->void:chapter_view=c.chapter,true)
	if notice: label(right,notice,16,GOLD).autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func continue_mission() -> void:
	var i:=b.story.current()
	if b.active:
		navigate("train" if b.connected else "rig")
		return
	if i==24:
		navigate("home")
		return
	mission_action(i)

func mission_action(i:int) -> void:
	if i in Campaign.JOBS:
		if not b.connected:
			power()
			if not b.connected: return
		if b.active and b.story.special!=i:
			navigate("brief")
			notice=tx("Deliver or return the current job first.","سفارش فعلی را تحویل بده یا پس بده.")
			return
		var lock:=b.story.gate(b,i,prefs.fa)
		if lock:
			if not b.site.gui(): expand_page()
			else:
				navigate("rig")
				slot=3 if b.slots[3]<1 else (1 if i in [8,21] else 2)
				if b.slots[4]!=1: slot=4
				elif b.slots[5]!=1: slot=5
			notice=lock
			return
		if i in [8,23] and not b.active:
			bench=Bench.new()
			navigate("bench")
			return
		if not b.active: b.begin_story(i)
		navigate("train")
		return
	match i:
		0: navigate("market" if Site.NONE in b.site.state.slice(0,3) else "home")
		1: power()
		3:
			if not b.site.gui(): expand_page()
			elif b.slots[3]!=1:
				navigate("rig")
				slot=3
			else: navigate("brief")
		9,14,15,19: expand_page()
		4,5,10:
			navigate("rig")
			slot={4:5,5:4,10:3}[i]
		6,20:
			navigate("chip")
			spec=[1,1,1,0] if i==6 else [3,1,2,b.slots[0]]
			if spec[3]<0: spec[3]=0
			if b.hardware.designs.has(spec): show_design()
		7:
			if not b.site.ready(3): navigate("market")
			elif not b.site.network(): navigate("wire")
			else:
				navigate("terminal")
				if page=="terminal": open_tab(1)
		16: navigate("wire")
		17,18: navigate("lab")

func cooling(v:Control) -> void:
	if b.result.get("fixed",false):
		label(v,tx("Cooling restored   /   2× throughput","خنک‌کاری فعال   •   سرعت دو برابر"),17,GREEN)
		return
	if b.stressed():
		label(v,tx("Fan fault! Speed reduced to 45%.","خرابی فن! سرعت به ۴۵٪ رسید."),18,GOLD,true)
	button(v,tx("Route the fan circuit   /   2× speed","مدار فن را وصل کن   •   سرعت دو برابر"),navigate.bind("trace"),true)

func trace() -> void:
	var v:=panel(399,140,482,520,35)
	label(v,tx("Fan controller","مدار کنترل فن"),26,GREEN,true)
	label(v,tx("Trace 1 to 6 in order. Drag or tap each contact.","از ۱ تا ۶ به ترتیب بکش یا روی هر نقطه بزن."),17)
	label(v,tx("A wrong contact resets the circuit.","اگر اشتباه کنی از اول شروع می‌شود."),16,FADE)
	var board:=TraceBoard.new()
	v.add_child(board)
	board.solved.connect(func()->void:
		var training:=b.remaining>0
		b.repair()
		beep(1050)
		if training: navigate("train")
		else: navigate("missions")
		notice=tx("Circuit repaired!","مدار تعمیر شد!")
		refresh())
	label(v,tx("Reward   /   2× training","پاداش   •   دو برابر شدن سرعت") if b.remaining>0 else tx("Repair fee   /   +$45","دستمزد تعمیر   •   ۴۵ دلار"),18,GOLD)
