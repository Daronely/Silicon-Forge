class_name TerminalView
extends RefCounted

# Guided controls and the keyboard shell share the same game commands.
var ui:Node
var b:Business
var body:VBoxContainer
var fa:bool

func render(owner:Node,panel:VBoxContainer) -> void:
	ui=owner
	b=ui.b
	body=panel
	fa=ui.prefs.fa
	var tabs:HBoxContainer=ui.row(body)
	var titles:=[t("Client work","سفارش‌ها"),t("Database","پایگاه داده"),t("Upgrade","ارتقای سیستم"),t("Command line","خط فرمان")]
	for i in 4:
		key(tabs,titles[i],ui.open_tab.bind(i),ui.terminal_tab==i,44)
	ui.line(body)
	if ui.terminal_tab==3:
		ui.shell(body)
		return
	match ui.terminal_tab:
		0: client()
		1: database()
		2: upgrades()
	if ui.notice:
		ui.label(body,ui.notice,17,"ffffff",true)

func t(en:String,local:String) -> String:
	return local if fa else en

func key(parent:Control,text:String,action:Callable,primary:bool=false,height:int=49) -> void:
	var btn:Button=ui.button(parent,text,action,primary,"",height,18)
	btn.add_theme_stylebox_override("normal",ui.style("f0f4f5" if primary else "1c2024",9,"f3f3f3" if primary else "42484f"))
	btn.add_theme_stylebox_override("hover",ui.style("ffffff" if primary else "373b42",9,"ffffff"))
	for state in ["font_color","font_hover_color","font_focus_color"]:
		btn.add_theme_color_override(state,Color("0e1318" if primary else "f3f3f3"))

func copy(text:String,size:int=19) -> void:
	var l:Label=ui.label(body,text,size,"c7ced7")
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART

func title(text:String) -> void:
	ui.label(body,text,29,"ffffff",true)

func command(text:String,cmd:String,primary:bool=true) -> void:
	key(body,text,ui.run_cmd.bind(cmd),primary)

func client() -> void:
	var stage:=0 if not b.active else (1 if not b.result else 2)
	var steps:HBoxContainer=ui.row(body)
	var names:=[t("01   Pick a job","۱   انتخاب سفارش"),t("02   Train","۲   آموزش مدل"),t("03   Deliver","۳   تحویل و دریافت پول")]
	for i in 3:
		var l:Label=ui.label(steps,names[i],18,"ffffff" if i==stage else "929ba5",i==stage)
		l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	var track:HBoxContainer=ui.row(body)
	for i in 3:
		var mark:=ColorRect.new()
		mark.custom_minimum_size.y=4
		mark.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		mark.color=Color("f0f2f5" if i<=stage else "333942")
		track.add_child(mark)
	ui.space(body,5)
	if not b.active:
		if ui.receipt>0:
			title(t("Delivered! You earned $%d","مدل تحویل شد! %d دلار گرفتی")%ui.receipt)
			copy(t("Nika can now plan her next orchid shipment." if b.sales==1 and ui.nika else "Your client can start using the model.","نیکا حالا می‌داند برای هفته بعد چند گلدان آماده کند." if b.sales==1 and ui.nika else "مشتری حالا می‌تواند از مدل تو استفاده کند."))
			key(body,t("Continue mission","ادامهٔ مأموریت"),ui.continue_mission,true)
			key(body,t("Spend my earnings","ارتقای کارگاه با درآمدم"),ui.open_tab.bind(2))
			return
		var lock:=b.story.gate(b,-1,fa)
		if lock:
			title(t("Next step","قدم بعدی"))
			copy(lock)
			key(body,t("Continue mission","ادامهٔ مأموریت"),ui.continue_mission,true)
			key(body,t("Upgrade","ارتقا"),ui.open_tab.bind(2))
			return
		title(t("Help Nika at the greenhouse","به نیکا در گلخانه کمک کن") if b.sales==0 else t("Choose a client","یک سفارش انتخاب کن"))
		if b.sales==0:
			copy(t("Teach the computer to predict how many flowers will sell. The first job uses your starter PC.","به رایانه یاد بده چند گلدان فروش می‌رود. برای سفارش اول، همین سیستم کافی است."))
		else: copy(t("The first offer is the easiest. More demanding jobs pay more.","اولین پیشنهاد ساده‌تر است. سفارش‌های سخت‌تر درآمد بیشتری دارند."))
		for i in (1 if b.sales==0 else 3):
			var j:=b.contract(i)
			var name:String=t("Nika’s greenhouse","گلخانه نیکا") if b.sales==0 and i==0 else j.client
			var tag:String=t("Accept %d","پذیرش %d")%(i+1)
			command("%s     /     %s     •     %s     /     $%d"%[tag,name,ui.task_name(j.task),j.reward],"accept "+str(i+1),i==0)
		return
	var j:=b.job()
	var r:=b.forecast() if not b.result else b.result
	if b.remaining>0:
		title(t("Learning from examples…","رایانه دارد از نمونه‌ها یاد می‌گیرد…"))
		ui.timer=ui.label(body,"",20,"ffffff")
		ui.meter=ProgressBar.new()
		ui.meter.custom_minimum_size.y=32
		ui.meter.add_theme_stylebox_override("fill",ui.style("8d98a6"))
		body.add_child(ui.meter)
		ui.cooling(body)
		return
	if b.result:
		if r.pass:
			title(t("Ready for your client","مدل برای تحویل آماده است"))
			copy(t("The model meets both targets. Deliver it to get paid.","دقت و سرعت مدل کافی است. برای دریافت پول، مدل را تحویل بده."))
			command(t("Deliver   +$%d","تحویل و دریافت %d دلار")%j.reward,"sell")
		else:
			title(t("Try another run","دوباره تلاش کن"))
			copy(b.failure(fa))
			command(t("Discard failed run","پاک کردن نتیجه ناموفق"),"discard")
	else:
		title(ui.task_name(j.task))
		var ok:bool=r.pass and r.memory<=b.hardware.totals(b.slots).memory
		copy(t("Settings look good. Start training and wait for the progress bar to fill.","تنظیمات مناسب است. آموزش را شروع کن و صبر کن تا نوار پر شود.") if ok else b.failure(fa))
		command(t("Train   /   $%d","شروع آموزش   /   %d دلار")%r.cost,"train",ok)
		var actions:HBoxContainer=ui.row(body)
		key(actions,t("Switch preset","تغییر تنظیمات"),ui.run_cmd.bind("tune"),not ok)
		key(actions,t("Cancel job","لغو سفارش"),ui.run_cmd.bind("cancel"))
	ui.line(body)
	ui.metric(body,t("Accuracy needed","دقت لازم"),"%d%%   /   %d%%"%[r.accuracy,j.target])
	ui.metric(body,t("Response time / limit","زمان پاسخ و سقف مجاز"),"%d ms   /   %d ms"%[r.latency,j.limit])
	ui.metric(body,t("Profit after costs","سود پس از کسر هزینه"),"$%d"%((j.reward if r.pass else 0)-r.cost))

func database() -> void:
	title(t("Find records faster","جست‌وجوی سریع در داده‌ها"))
	if b.sales>=2 and b.site.db_jobs==0: copy(Campaign.MESSAGES[1][int(fa)])
	if not b.site.network():
		copy(t("You need Wi-Fi. Buy a router in Supply, put it on the wall and connect WAN.","اول مودم را از تجهیزات بخر. آن را روی دیوار نصب کن و کابل اینترنت را به WAN وصل کن."))
		key(body,t("Open Supply","خرید تجهیزات"),ui.navigate.bind("market"),true)
		key(body,t("Connect cables","اتصال کابل‌ها"),ui.navigate.bind("wire"))
		return
	var q:=OrderDatabase.request(b.site.db_jobs)
	copy(t("Read the word after WHERE. Choose the same word below to build an index, like the index of a book.","کلمه بعد از WHERE را پیدا کن. همان کلمه را از پایین انتخاب کن تا مثل فهرست کتاب، پیدا کردن اطلاعات آسان شود."))
	var sql:Label=ui.label(body,"SELECT * FROM orders WHERE %s = %d"%[q.key,q.value],23,"ffffff",true)
	sql.text_direction=Control.TEXT_DIRECTION_LTR
	sql.add_theme_font_override("font",ui.mono)
	var h:HBoxContainer=ui.row(body)
	for field in ["region","client","sku"]:
		key(h,"index "+field,ui.run_cmd.bind("index "+field))
	ui.terminal_status=ui.label(body,"",18,"d4dae2")
	ui.status_line()

func upgrades() -> void:
	title(t("Your computer","رایانه تو"))
	var stats:=b.hardware.totals(b.slots)
	ui.metric(body,t("Memory","حافظه"),"%d GB"%stats.memory)
	ui.metric(body,t("Power","مصرف برق"),"%d W"%stats.watts)
	if not b.site.gui(): copy(t("Install a Pro PC to unlock the desktop and speed up training.","سیستم پیشرفته را نصب کن تا به محیط گرافیکی برسی و مدل‌ها را سریع‌تر آموزش بدهی."))
	else: key(body,t("Open desktop","ورود به دسکتاپ"),ui.navigate.bind("brief"),true)
	command(t("Desktop upgrade and expansion","ارتقای سیستم و گسترش خانه"),"upgrade",not b.site.gui())
	command(t("Supply","تجهیزات"),"shop",false)
