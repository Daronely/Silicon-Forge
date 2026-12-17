extends Interface

var b:=Business.new()
var build_buttons:Dictionary={}
var counter:Label
var place:=1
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
var speed:=1
var offer:=0
var spec:=[1,1,1,0]
var cpu_page:=0
var meter:ProgressBar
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
	preview.migrate(1,true)
	mono.base_font=preload("res://assets/PlexMono.ttf")
	mono.fallbacks=[FONT]
	add_child(world)
	world.frame("title",true)
	world.station.connect(go)
	world.selected.connect(func(i:int)->void:
		slot=i
		cpu_page=0
		notice=""
		refresh())
	refresh()

func path(n:int) -> String:
	return Save.slot(n) if test_dir.is_empty() else test_dir+str(n)+".json"

func persist() -> void:
	if session and not Save.write(b,path(save_id)): notice=tx("Save failed","ذخیره انجام نشد")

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
	session=true
	log_text=""
	console_line=""
	show_db=false
	order_page=0
	place=1
	save_id=n
	offer=b.offer
	spec=[1,1,1,0]
	speed=1
	page="home"
	persist()

func refresh() -> void:
	if is_instance_valid(prompt) and page=="terminal": console_line=prompt.text
	prompt=null
	output=null
	terminal_status=null
	build_buttons.clear()
	counter=null
	wire_status=null
	next_tip=null
	for c in hud.get_children():
		hud.remove_child(c)
		c.queue_free()
	meter=null
	timer=null
	wallet=null
	server_timer=null
	var title:=page in MENUS and not session
	world.site=preview if title else b.site
	var state:=[title,b.lab,b.decor,b.light,b.servers,world.site.state.duplicate(),world.site.position,world.site.powered,world.site.cables.duplicate(),world.site.gui()]
	var changed:=state!=room_state
	if changed:
		world.build_room(1 if title else b.lab,b.decor,b.light,b.servers)
		room_state=state
	world.key_light.shadow_enabled=prefs.shadows
	world.persian=prefs.fa
	world.live=b.connected
	world.running=b.remaining>0 and page not in MENUS
	world.picking=page in ["home","rig","chip"]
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
	if page in ["wire","terminal"]: stage=page
	world.frame(stage,changed)
	header()
	if page=="home": home()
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
			"brief": brief(v)
			"train": train(v)
			"rig": hardware(v)
			"chip": designer(v)
			"store": store(v)
			"lab": lab(v)
		var foot:=panel(20,686,738,94,15)
		label(foot,notice if notice else guidance(),18,GOLD if notice else GREEN,true)
		label(foot,tx("R  Reset view     /     Esc  Home     /     1–4  Monitor apps","بازنشانی دوربین R     •     خانه Esc     •     برنامه‌های مانیتور ۱ تا ۴"),15,FADE)

func guidance() -> String:
	if page=="market": return route_hint()
	if page=="chip":
		return tx("Select specifications. Build the chip and fit it in the case.","مشخصات را انتخاب کن، پردازنده را بساز و در کیس نصب کن.")
	if page=="rig" and b.result: return tx("Finish the current run before swapping parts.","پیش از تعویض قطعات، تکلیف مدل قبلی را مشخص کن.")
	if page=="rig" and slot==1: return tx("Match socket letters. CU measures computing power.","حرف سوکت پردازنده و برد باید یکی باشد. CU یعنی توان پردازش.")
	if page=="train" and b.active and b.connected and not b.result:
		return tx("Green metrics meet the contract. Extra epochs may hurt accuracy.","اعداد سبز یعنی هدف تأمین شده. دورهای زیاد ممکن است دقت را کم کند.")
	return Tutorial.hint(b,prefs.fa)

func navigate(target:String) -> void:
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
			get_tree().quit(),false,"",49,19)
		space(v,10)
		line(v)
		languages(v)
		label(v,"HOME LAB     /     v0.3.0",14,FADE)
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
		metric(v,tx("Sound","بلندی صدا"),"%d%%"%(prefs.volume*25))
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
	button(h,tx("Menu","منو"),pause_game)
	button(h,tx("Home","خانه"),navigate.bind("home"),page=="home")
	button(h,tx("Build","ساخت"),navigate.bind("chip"),page=="chip")
	button(h,tx("Supply","تجهیزات"),navigate.bind("market"),page=="market")
	label(h,tx("Lab %d","سطح %d")%(b.lab+1),18,FADE).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label(h,tx("%d delivered","%d فروش")%b.sales,17,WHITE).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	wallet=label(h,"$ %d"%b.cash,22,GREEN,true)
	wallet.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	button(h,tx("Save","ذخیره"),func()->void:
		notice=tx("Saved to slot %d","در جایگاه %d ذخیره شد")%save_id)
	if page!="home":
		button(h,tx("Close case","بستن کیس") if page=="rig" else tx("Back","بازگشت"),navigate.bind("home"))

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
	var v:=panel(100,662,1080,120,15)
	var h:=row(v)
	if not b.site.basic():
		button(h,tx("Order & install","خرید و نصب تجهیزات"),navigate.bind("market"),true)
		button(h,tx("Design CPU","طراحی پردازنده"),navigate.bind("chip"))
		counter=label(h,"",17,GOLD)
		counter.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	else:
		button(h,tx("Monitor","مانیتور") if b.connected else tx("Power on","روشن کردن"),navigate.bind("brief"),true)
		button(h,tx("Open case","باز کردن کیس"),navigate.bind("rig"))
		button(h,tx("Cables","سیم‌کشی"),navigate.bind("wire"))
		button(h,tx("Terminal","ترمینال"),navigate.bind("terminal"))
		button(h,tx("Expansion","گسترش خانه"),expand_page)
	h=row(v)
	next_tip=label(h,notice if notice else route_hint(),17,GOLD if notice else WHITE)
	if b.site.basic(): counter=label(h,"",15,FADE)
	update_orders()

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
		var h:=row(v)
		for i in 3:
			button(h,tx("Offer %d","پیشنهاد %d")%(i+1),func()->void:offer=i,offer==i)
	var j:=b.contract(offer)
	if offer==2 and b.sales>=3:
		label(v,tx("Pro tier   /   Try 24 GB and a faster GPU","سطح حرفه‌ای   /   رم ۲۴ و گرافیک قوی‌تر پیشنهاد می‌شود"),16,GOLD)
	label(v,j.client,22,GREEN,true)
	label(v,task_name(j.task),20)
	var desc:=[tx("Predict next week's orders.","تعداد سفارش‌های هفته بعد را تخمین بزن."),tx("Route messages to the right team.","پیام‌ها را بر اساس موضوع به تیم درست بفرست."),tx("Detect flawed lenses from photos.","از روی عکس، لنزهای معیوب را پیدا کن.")]
	label(v,desc[j.task],16,FADE)
	line(v)
	metric(v,tx("Minimum accuracy","حداقل دقت"),"%d%%"%j.target)
	metric(v,tx("Maximum latency","حداکثر زمان پاسخ"),tx("%d ms","%d میلی‌ثانیه")%j.limit)
	metric(v,tx("Revenue","مبلغ قرارداد"),"$%d"%j.reward,GREEN)
	line(v)
	if b.active:
		button(v,tx("Train model","آموزش مدل") if b.connected else tx("Open case","باز کردن کیس"),navigate.bind("train" if b.connected else "rig"),true)
		if b.result.is_empty(): button(v,tx("Return contract","بازگرداندن سفارش"),func()->void:b.active=false)
	else:
		button(v,tx("Accept contract","پذیرش سفارش"),func()->void:
			b.active=true
			b.offer=offer
			navigate("train" if b.connected else "rig"),true)
	label(v,tx("All metrics are simulated.","همه اعداد بازی شبیه‌سازی شده‌اند."),15,FADE)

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
	label(v,tx("Purchases go to the case inventory.","قطعه خریداری‌شده را در کیس نصب کن."),16,FADE)
	for i in 6:
		var p:=b.hardware.part(i,1)
		var price:=tx("Owned","موجود") if b.owned.has(i+6) else "$%d"%p.price
		button(v,names()[i]+"   /   "+p.title+"   •   "+details(i,p)+"    "+price,func()->void:
			notice=explain(b.buy(i))
			if not notice: notice=tx("Added to your collection.","به فهرست قطعات اضافه شد."),false,"",44,16)
	label(v,tx("Sell once to unlock the store.","با اولین فروش، فروشگاه باز می‌شود.") if not b.sales else tx("Keep $%d for training.","برای آموزش %d دلار کنار بگذار.")%b.reserve(),16,GOLD)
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

func train(v:Control) -> void:
	var j:=b.job()
	label(v,tx("Training   /   ","آموزش   /   ")+task_name(j.task),22,WHITE,true)
	if not b.active or not b.connected:
		label(v,tx("Connect your rig first.","ابتدا برق و خنک‌کننده را وصل کن.") if b.active else tx("Choose a client first.","ابتدا یک سفارش بپذیر."),18)
		button(v,tx("Open case","باز کردن کیس") if b.active else tx("View jobs","مشاهده سفارش‌ها"),navigate.bind("rig" if b.active else "brief"),true)
		return
	var r:=b.forecast() if b.result.is_empty() else b.result
	if b.result.is_empty():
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
		line(v)
	elif b.remaining>0:
		timer=label(v,"",23,GREEN)
		meter=ProgressBar.new()
		meter.custom_minimum_size.y=32
		meter.add_theme_stylebox_override("fill",style("188f80"))
		v.add_child(meter)
		var h:=row(v)
		for rate in [1,4,16]:
			button(h,"%d×"%rate,func()->void:speed=rate,speed==rate)
		label(v,tx("You can leave this screen while training.","هنگام آموزش می‌توانی به خانه یا کارگاه بروی."),17,FADE)
		return
	else:
		label(v,tx("Ready to ship","آماده تحویل") if r.pass else tx("Targets missed","هدف‌ها تأمین نشد"),24,GREEN if r.pass else GOLD)
	metric(v,tx("Accuracy / minimum","دقت و حداقل هدف"),"%d%%   /   %d%%"%[r.accuracy,j.target],GREEN if r.accuracy>=j.target else GOLD)
	metric(v,tx("Latency / maximum","زمان پاسخ و حداکثر مجاز"),"%d   /   %d ms"%[r.latency,j.limit],GREEN if r.latency<=j.limit else GOLD)
	metric(v,tx("Power + data","برق و داده"),"$%d + $%d"%[r.cost-b.cfg[1]*12,b.cfg[1]*12])
	metric(v,tx("Expected profit","سود این آموزش"),"$%d"%((j.reward if r.pass else 0)-r.cost))
	if not b.result:
		button(v,tx("Start training   /   $%d","شروع آموزش   /   %d دلار")%r.cost,func()->void:notice=explain(b.start()),true)
	elif r.pass:
		button(v,tx("Deliver model   +$%d","تحویل مدل و دریافت %d دلار")%j.reward,func()->void:
			if b.sell():
				page="lab"
				notice=tx("Delivered!  +$%d","سفارش تحویل شد. درآمد %d دلار")%j.reward,true)
	else:
		label(v,tx("Try cleaner data or a smaller model.","داده بهتر یا مدل کوچک‌تر را امتحان کن."),17,FADE)
		button(v,tx("Discard and retune","حذف نتیجه و تنظیم دوباره"),func()->void:b.result={},true)

func _process(delta:float) -> void:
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
	if page=="home":
		var mouse:=get_viewport().get_mouse_position()
		var hit:=world.point_at(mouse) if mouse.y>90 and mouse.y<656 else ""
		hover.visible=not hit.is_empty()
		if hover.visible:
			hover.text={"brief":tx("Monitor","مانیتور"),"lab":tx("Data center","مرکز داده"),"wire":tx("Network","شبکه"),"rig":tx("Open case","باز کردن کیس")}[hit]
			hover.position=Vector2(minf(1110,mouse.x+16),mouse.y-40)
	var paid:=b.host(delta)
	if paid and wallet: wallet.text="$ %d"%b.cash
	if server_timer:
		server_timer.text=tx("Next payout in %d s   /   $%d","پرداخت بعدی تا %d ثانیه دیگر   /   %d دلار")%[ceili(20-b.income_clock),(b.servers-b.workers)*12] if b.servers else tx("No active servers","سرور فعالی نداری")
	last_save+=delta
	if paid or (last_save>=1 and (b.servers or b.remaining>0 or Site.SHIPPING in b.site.state or Site.BUILDING in b.site.state)):
		persist()
		last_save=0
	if b.remaining<=0: return
	b.advance(delta*speed*(b.multiplier()))
	if meter:
		timer.text=tx("Training   /   %d s left","در حال آموزش   /   %d ثانیه مانده")%ceili(b.remaining/(speed*b.multiplier()))
		meter.value=100*(1-b.remaining/b.result.duration)
	if b.remaining==0:
		beep(990)
		notice=tx("Training finished. Open Train for results.","آموزش تمام شد. نتیجه را در بخش آموزش ببین.")
		refresh()

func _notification(what:int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST: persist()

func _unhandled_key_input(e:InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo: return
	if page=="terminal" and e.keycode not in [KEY_ESCAPE,KEY_F11]: return
	if e.keycode==KEY_F11:
		prefs.full=not prefs.full
		prefs.apply(get_window())
		refresh()
	elif e.keycode==KEY_ESCAPE:
		if page=="settings": prefs=Preferences.new()
		if page=="home": persist()
		if page=="menu" and session: go("home")
		elif page in MENUS or page=="home": go("menu")
		else: go("home")
	elif page not in MENUS and e.keycode>=KEY_1 and e.keycode<=KEY_4:
		go(APPS[e.keycode-KEY_1])

func equipment(i:int) -> String:
	var en:=["Desk","PC kit • 6 parts","Monitor","Wi-Fi router","Room extension","Rack A","Pro PC • desktop","Second room","Rack B"]
	var fa:=["میز","کیس با شش قطعه","مانیتور","مودم وای‌فای","گسترش خانه","رک اول","سیستم پیشرفته و دسکتاپ","اتاق دوم","رک دوم"]
	return fa[i] if prefs.fa else en[i]

func route_hint() -> String:
	if b.site.state[0]==Site.BUILDING: return tx("Desk under construction. Install the PC and display next.","میز در حال ساخت است. پس از آن کیس و مانیتور را نصب کن.")
	if not b.site.ready(0): return tx("Buy a desk, PC and monitor. Pick the desk location before installation.","میز، کیس و مانیتور بخر. قبل از نصب، جای میز را انتخاب کن.")
	if not b.site.basic(): return tx("Install the PC and monitor once the packages arrive.","پس از تحویل، کیس و مانیتور را روی میز نصب کن.")
	if not b.connected: return tx("Power on to check the cables.","سیستم را روشن کن تا اتصال سیم‌ها بررسی شود.")
	if b.site.ready(3) and not b.site.network(): return tx("Connect Wi-Fi in Cables.","از بخش سیم‌کشی مودم را وصل کن.")
	if not b.site.gui(): return tx("Use the terminal for jobs. The Pro PC unlocks desktop apps.","در ترمینال سفارش بگیر. سیستم پیشرفته محیط گرافیکی را باز می‌کند.")
	if b.site.racks() and not b.site.linked(): return tx("Connect the rack to LAN.","کابل شبکه رک را وصل کن.")
	return Tutorial.hint(b,prefs.fa)

func expand_page() -> void:
	order_page=1
	page="market"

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
		label(v,tx("Desk position","جای میز در اتاق"),17,FADE)
		var h:=row(v)
		for j in 3:
			var name_text:String=[tx("Window","کنار پنجره"),tx("Center","وسط"),tx("Front","جلو")][j]
			button(h,name_text,func()->void:
				if b.site.state[0]<Site.BUILDING: place=j
				else: notice=tx("Desk already placed.","میز قبلاً نصب شده است."),(b.site.position if b.site.state[0]>=Site.BUILDING else place)==j)
		label(v,tx("PC and display need a desk. Wi-Fi enables database jobs.","کیس و مانیتور به میز نیاز دارند. وای‌فای سفارش داده را باز می‌کند."),15,FADE)
	else:
		label(v,tx("Pro adds 24 GB, a desktop and +0.5× training speed.","سیستم پیشرفته رم ۲۴، دسکتاپ و نیم واحد سرعت اضافه می‌کند."),15,FADE)
		label(v,tx("Racks need a room extension and Wi-Fi. Wire the LAN port.","رک به فضای بیشتر و وای‌فای نیاز دارد. کابل شبکه را هم وصل کن."),15,FADE)
	metric(v,tx("Reserved for essentials","بودجه ضروری"),"$%d"%b.reserve(),GOLD)
	if b.site.basic(): button(v,tx("Monitor","مانیتور") if b.connected else tx("Power on","روشن کردن"),navigate.bind("brief"),true)

func supply(i:int) -> void:
	match b.site.state[i]:
		Site.NONE:
			if not b.site.allowed(i):
				notice={4:tx("Install the basics first.","وسایل اولیه را نصب کن."),5:tx("Expand the room and install Wi-Fi.","خانه را بزرگ کن و مودم نصب کن."),6:tx("Set up the first PC first.","ابتدا سیستم اولیه را نصب کن."),7:tx("Install rack A first.","اول رک اول را نصب کن."),8:tx("Build the second room.","اتاق دوم را بساز.")}.get(i,"")
			else: notice=explain(b.order(i))
		Site.BOXED:
			if not b.site.install(i,place): notice=tx("Install the desk first.","اول میز را نصب کن.")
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
			Site.BOXED: status=tx("Install  %ds","نصب در %d ثانیه")%Site.BUILD[i]
			Site.BUILDING: status=tx("Building  %ds","ساخت تا %d ثانیه")%ceili(b.site.times[i])
			Site.READY: status=tx("Installed","نصب شده")
		if build_buttons.has(i):
			build_buttons[i].text=status
			build_buttons[i].disabled=b.site.state[i] in [Site.SHIPPING,Site.BUILDING]
		if b.site.state[i] in [Site.SHIPPING,Site.BUILDING,Site.BOXED]:
			queue.append(equipment(i)+"  /  "+status)
	if counter:
		counter.text=tx("Right drag to orbit   •   R to reset","چرخش با کلیک راست    •    بازنشانی R") if queue.is_empty() else queue[0]+("   +%d"%(queue.size()-1) if queue.size()>1 else "")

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
	else: wire_status.text=tx("Wrong port. Match the codes.","سوکت اشتباه است. کدها را بررسی کن.")
	wire_status.add_theme_color_override("font_color",Color(GREEN if ok else GOLD))

func mono_button(v:Control,title:String,cmd:String) -> void:
	var key:=button(v,title,run_cmd.bind(cmd),false,cmd,37,16)
	key.add_theme_stylebox_override("normal",style("191b1d",5,"45484a"))
	key.add_theme_stylebox_override("hover",style("414345",5,"ffffff"))
	key.add_theme_color_override("font_color",Color.WHITE)

func terminal() -> void:
	var v:=panel(120,108,1040,663,26,"050608ff")
	v.add_theme_constant_override("separation",7)
	v.layout_direction=Control.LAYOUT_DIRECTION_LTR
	label(v,"FORGE OS    /    TTY 01                                     "+("WLAN • ONLINE" if b.site.network() else "LOCAL"),20,"ffffff",true)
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
	var hint:=tx("Start with jobs, accept 1, train and sell.","برای شروع، سفارش‌ها را ببین، یکی را بپذیر، آموزش بده و بفروش.")
	if b.active:
		hint=tx("Tune switches between a cheap run and a high accuracy run.","تنظیم مدل بین حالت اقتصادی و دقت بالا جابه‌جا می‌شود.")
	if b.result and b.remaining<=0:
		hint=tx("Ready to deliver. Use sell.","مدل آماده است. فروش را بزن.") if b.result.pass else tx("Discard and tune for higher accuracy.","نتیجه ناموفق را حذف کن و با تنظیم مدل دقت را بالا ببر.")
	if show_db:
		hint=tx("Choose the column after WHERE to build the right index.","ستونی را که بعد از WHERE نوشته شده برای ساخت ایندکس انتخاب کن.")
	label(v,hint,17,"cccccc").horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var h:=row(v)
	mono_button(h,tx("Jobs","سفارش‌ها"),"jobs")
	for i in 3: mono_button(h,tx("Accept %d","پذیرش %d")%(i+1),"accept "+str(i+1))
	mono_button(h,tx("Cancel","لغو سفارش"),"cancel")
	h=row(v)
	mono_button(h,tx("Tune","تنظیم مدل"),"tune")
	mono_button(h,tx("Train","شروع آموزش"),"train")
	mono_button(h,tx("Speed","سرعت")+"   %d×"%speed,"speed")
	mono_button(h,tx("Deliver","فروش"),"sell")
	mono_button(h,tx("Discard","حذف ناموفق"),"discard")
	h=row(v)
	mono_button(h,tx("Database","پایگاه داده"),"db")
	for col in ["region","client","sku"]: mono_button(h,"index "+col,"index "+col)
	h=row(v)
	mono_button(h,tx("Hardware info","مشخصات"),"status")
	mono_button(h,tx("Supply","تجهیزات"),"shop")
	mono_button(h,tx("Desktop upgrade","ارتقای سیستم"),"upgrade")
	if b.site.gui(): mono_button(h,tx("Desktop","دسکتاپ"),"desktop")
	label(v,tx("Pro PC unlocks the graphical desktop. Connect Wi-Fi for database work.","سیستم پیشرفته محیط گرافیکی را باز می‌کند. برای کار با پایگاه داده، وای‌فای را وصل کن."),15,"aaaaaa").horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	status_line()

func status_line() -> void:
	if show_db and b.site.network():
		terminal_status.text="DB   /   %d JOBS     NEXT %ds     $%d"%[b.site.db_jobs,ceili(b.site.db_wait),b.cash]
		return
	if not b.active:
		terminal_status.text="IDLE    /    jobs     /    $%d"%b.cash
		return
	var j:=b.job()
	var r:=b.forecast() if not b.result else b.result
	var info:="ESTIMATE" if not b.result else ("READY" if r.pass else "FAILED")
	if b.remaining>0: info="RUN %ds"%ceili(b.remaining/(speed*b.multiplier()))
	terminal_status.text="%s  |  %s  |  ACC %d%% >= %d%%    LAT %d <= %d ms    -$%d   +$%d"%[j.client,info,r.accuracy,j.target,r.latency,j.limit,r.cost,j.reward]

func run_cmd(raw:String) -> void:
	var cmd:=prompt.text if raw=="submit" else raw
	cmd=cmd.strip_edges().to_lower()
	prompt.clear()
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
	if cmd=="speed":
		speed=4 if speed==1 else (16 if speed==4 else 1)
		return
	show_db=cmd=="db" or cmd.begins_with("index ")
	var response:=ForgeConsole.run(b,cmd,prefs.fa)
	if cmd.begins_with("index ") and b.site.network(): response+="\n"+ForgeConsole.run(b,"db",prefs.fa)
	log_text="$ "+cmd+"\n"+response if cmd!="clear" else ""
