class_name Campaign
extends RefCounted

const START:=[0,4,9,14,20,24]
const CHAPTERS:=[
	["Empty Room","اتاق خالی"],["The Workshop","کارگاه"],["AI Startup","استارتاپ هوش مصنوعی"],
	["Data Center","مرکز داده"],["Silicon Empire","امپراتوری سیلیکون"],["Sandbox","بازی آزاد"]]
# English and Persian objective pairs. IDs are persisted as bit positions.
const TASKS:=[
	["Place the desk, PC and display","میز، کیس و مانیتور را نصب کن"],
	["Connect three cables and boot","سه کابل را وصل کن و سیستم را روشن کن"],
	["Deliver Nika’s forecast","پیش‌بینی نیکا را تحویل بده"],
	["Upgrade the PC and reach two sales","سیستم را ارتقا بده و دو فروش داشته باش"],
	["Install a Glacier cooler","خنک‌کنندهٔ Glacier را نصب کن"],
	["Fit the Ion PSU and boot safely","پاور Ion را نصب کن و سیستم را روشن کن"],
	["Design and fabricate a CPU","یک پردازنده طراحی و تولید کن"],
	["Connect WAN and index Nika’s orders","اینترنت را وصل کن و ایندکس بساز"],
	["Relay deadline · 88% / 24 ms","مهلت پیام‌رسان • ۸۸٪ در ۲۴ میلی‌ثانیه"],
	["Unlock the Pro desktop","میزکار حرفه‌ای را باز کن"],
	["Install 24 GB of memory","حافظه را به ۲۴ گیگابایت برسان"],
	["Classify Vela’s camera images","تصاویر دوربین وِلا را دسته‌بندی کن"],
	["Avoid overfitting · 10k / 4 epochs","مهار بیش‌برازش • ۱۰ هزار نمونه و ۴ دور"],
	["Vela contract · 96% / 39 ms","قرارداد وِلا • ۹۶٪ در ۳۹ میلی‌ثانیه"],
	["Expand your room","خانه را بزرگ کن"],
	["Install your first rack","اولین رک را نصب کن"],
	["Wire LAN and WAN","کابل‌های LAN و WAN را وصل کن"],
	["Earn your first hosting payout","اولین اجارهٔ سرور را دریافت کن"],
	["Split servers between rent and AI","سرورها را بین اجاره و آموزش تقسیم کن"],
	["Double capacity with a second rack","با رک دوم ظرفیت را دو برابر کن"],
	["Install a 16-core custom chip","تراشهٔ اختصاصی ۱۶ هسته‌ای نصب کن"],
	["Efficiency race · at most 220 W","رقابت بهره‌وری • حداکثر ۲۲۰ وات"],
	["Ship a large enterprise vision model","مدل بزرگ تصویری سازمانی تحویل بده"],
	["Beat Neural Vector · rank #1","در آزمون نهایی از نورال وکتور جلو بزن"]]
const MESSAGES:=[
	["Nika   /   How many orchids should I prepare for next week?","نیکا   /   برای هفتهٔ بعد چند گلدان ارکیده آماده کنم؟"],
	["Nika   /   Orders doubled. Can you help me find each neighborhood faster?","نیکا   /   سفارش‌ها دو برابر شده. می‌توانی جست‌وجوی هر محله را سریع‌تر کنی؟"],
	["Vela Robotics   /   Our cameras miss damaged parts. Can you spot them before they leave the line?","وِلا رباتیک   /   بعضی قطعات خراب از خط رد می‌شوند. می‌توانی از روی عکس آن‌ها را پیدا کنی؟"],
	["Vela   /   Three factories need us now. Rent out spare machines or move them to training.","وِلا   /   حالا سه کارخانه منتظرند. سرورهای اضافه را اجاره بده یا برای آموزش نگه دار."],
	["Neural Vector leads the market. Win on power, scale and response time to take first place.","نورال وکتور صدر بازار را گرفته. در مصرف برق، اندازهٔ مدل و زمان پاسخ از آن جلو بزن."],
	["Nika   /   Your first computer helped one greenhouse. Now your lab serves a whole city. Keep building!","نیکا   /   رایانهٔ اولت به یک گلخانه کمک کرد. امروز یک شهر مشتری توست. باز هم بساز!"]]
const REWARDS:=[["Parts store","فروشگاه قطعات"],["$150","۱۵۰ دلار"],["$300","۳۰۰ دلار"],["$500","۵۰۰ دلار"],["Rank #1 + Sandbox","رتبهٔ یک و بازی آزاد"],["Unlimited play","ادامهٔ آزاد"]]
# client, task, accuracy, latency, reward
const JOBS:={2:["Orchid Supply",0,76,65,320],8:["Relay Mail",1,88,24,480],
	11:["Vela Robotics",2,90,32,650],12:["Vela Robotics",2,87,35,560],
	13:["Vela Robotics",2,96,39,1100],21:["Kite Freight",0,91,16,850],
	22:["Atlas Vision",2,96,34,1450],23:["Neural Vector",2,97,29,2500]}

var flags:=0
var chapter:=0
var difficulty:=1
var special:=-1

func done(i:int) -> bool:
	return (flags & (1<<i))!=0

func mark(i:int) -> void:
	flags|=1<<i

func current() -> int:
	for i in 24:
		if not done(i): return i
	return 24

func contract() -> Dictionary:
	var a:Array=JOBS[special]
	return {"client":a[0],"task":a[1],"target":a[2],"limit":a[3],"reward":a[4]}

func update(b:Business) -> void:
	var s:=b.site
	var t:=b.hardware.totals(b.slots)
	var checks:={0:s.basic(),1:b.connected,3:b.sales>=2 and (s.gui() or b.slots.max()>0),
		4:b.slots[5]==1,5:b.slots[4]==1 and b.connected,6:not b.hardware.designs.is_empty(),
		7:s.db_jobs>0,9:s.gui(),10:t.memory>=24,14:b.lab>0,15:s.racks()>0,
		16:s.linked(),17:b.earnings>0,18:b.workers>0 and b.workers<b.servers,19:s.racks()>=2,
		20:b.slots[1]>=4 and b.hardware.designs[b.slots[1]-4][0]==3}
	for i in checks:
		if checks[i]: mark(i)
	while chapter<5 and current()>=START[chapter+1]:
		b.cash+=[0,150,300,500,0][chapter]
		chapter+=1

func requirement(b:Business,fa:bool) -> String:
	match special:
		12:
			if b.cfg[0]!=0 or b.cfg[3]!=4: return "۱۰ هزار نمونه و ۴ دور انتخاب کن." if fa else "Use 10k records and 4 epochs."
		21:
			if b.hardware.totals(b.slots).watts>220: return "مصرف را به ۲۲۰ وات برسان. گرافیک پایه را امتحان کن." if fa else "Stay under 221 W. Try the starter GPU."
		22,23:
			if b.cfg[2]!=2: return "مدل بزرگ را انتخاب کن." if fa else "Select the large model."
			if special==23 and (b.slots[1]<4 or b.hardware.designs[b.slots[1]-4][0]!=3 or b.workers<2):
				return "تراشهٔ ۱۶ هسته‌ای و دو سرور آموزش لازم است." if fa else "Fit 16 custom cores and assign two training servers."
	return ""

func pack() -> Dictionary:
	return {"flags":flags,"chapter":chapter,"difficulty":difficulty,"special":special}

func restore(data:Variant) -> bool:
	if not data is Dictionary: return false
	for k in pack():
		if not data.get(k) is float or data[k]!=int(data[k]): return false
		set(k,int(data[k]))
	return flags>=0 and flags<(1<<24) and chapter in range(6) and difficulty in range(3) and (special==-1 or special in JOBS)

func flags_to_count() -> int:
	var count:=0
	for i in 24:
		if done(i): count+=1
	return count
