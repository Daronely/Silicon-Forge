class_name Tutorial
extends RefCounted

static func step(b:Business) -> int:
	if not b.active: return 0
	if b.remaining>0: return 1
	if b.result: return 2
	if b.slots.has(-1): return 3
	if not b.connected: return 4
	return 5

static func hint(b:Business,fa:bool) -> String:
	var en:=["Click the monitor to choose a client.","Training now. Route the fan circuit for double speed.","Check your results on the monitor.","Open the case and install the six parts.","Connect the power and cooling in the case.","Open Train and match the client targets."]
	var f:=["برای انتخاب سفارش روی مانیتور بزن.","برای سرعت دو برابر، مدار فن را وصل کن.","نتیجه را روی مانیتور بررسی کن.","کیس را باز کن و شش قطعه را نصب کن.","در کیس، برق و خنک‌کننده را وصل کن.","در بخش آموزش به هدف‌های مشتری برس."]
	return f[step(b)] if fa else en[step(b)]

static func phase(b:Business) -> int:
	if b.sales>0: return 6
	var s:=b.site
	if Site.NONE in s.state.slice(0,3): return 0
	if not s.ready(0): return 1
	if not s.basic(): return 2
	if not b.connected: return 3
	return 5 if b.active else 4

static func pickup(b:Business) -> int:
	for i in 9:
		if b.site.can_pick(i): return i
	return -1

static func objective(b:Business,fa:bool) -> String:
	var stage:=phase(b)
	if stage==1 and b.site.state[0]==Site.SHIPPING:
		return "میز در راه است. وقتی رسید روی بسته بزن." if fa else "Your desk is on its way. Click the box when it arrives."
	if stage in [1,2] and pickup(b)<0:
		return "صبر کن تا تحویل یا نصب تمام شود." if fa else "Wait for the delivery or installation to finish."
	if stage==5 and b.remaining>0: return "آموزش در حال انجام است." if fa else "Your model is training."
	if stage==5 and b.result: return "نتیجه را روی مانیتور بررسی کن." if fa else "Check the results on your monitor."
	var en:=["Order the desk, PC and monitor.","Click the desk box, then click a green spot.","Place the PC and monitor on the desk.","Turn on the PC and match the three cables.","Open the monitor and take the first job.","Start training, then deliver your model.","Try a Pro upgrade or connect Wi-Fi for data jobs."]
	var f:=["میز، کیس و مانیتور را سفارش بده.","بسته میز را بردار و روی یک نقطه سبز بزن.","بسته‌های کیس و مانیتور را روی میز بگذار.","سیستم را روشن کن و سه کابل را وصل کن.","مانیتور را باز کن و سفارش اول را بپذیر.","آموزش را شروع کن و مدل را تحویل بده.","سیستم را ارتقا بده یا برای کار با داده، مودم وصل کن."]
	return f[stage] if fa else en[stage]

const LESSONS:=[
	["Order the starter kit, then place each box on a green spot.","بستهٔ شروع را بخر. هر جعبه را روی یک نقطهٔ سبز بگذار."],
	["Power on, match both AC leads and HDMI, then boot again.","روشن کن، دو برق و HDMI را وصل کن و دوباره روشن کن."],
	["Take Nika’s order on the monitor. The default settings work.","سفارش نیکا را بگیر. تنظیمات اولیه برای آموزش کافی است."],
	["Install Pro from Expansion, then sell a second model.","از گسترش خانه، سیستم Pro را نصب کن و مدل دوم را بفروش."],
	["Open the case. Replace Breeze with Glacier for more cooling.","داخل کیس، به‌جای Breeze خنک‌کنندهٔ Glacier را بگذار."],
	["Fit Ion in the power slot. Check watts, then boot the PC.","پاور Ion را نصب کن. مصرف را ببین و سیستم را روشن کن."],
	["Try 8 cores, 3.2 GHz, 7 nm, A. Build it, then fit it in the case.","۸ هسته، ۳٫۲ گیگاهرتز، ۷ نانومتر و A را بساز و نصب کن."],
	["Install Wi-Fi, wire WAN, then index the column after WHERE.","مودم را نصب و WAN را وصل کن. ستون بعد از WHERE را ایندکس کن."],
	["Fit 60 CU or more. Try 30k curated records and a micro model.","حداقل ۶۰ توان لازم است. ۳۰ هزار نمونهٔ منتخب و مدل کوچک را امتحان کن."],
	["Buy Pro in Expansion. Place the delivery beside the PC.","از گسترش خانه Pro بخر و بسته را کنار رایانه قرار بده."],
	["Fit Pulse in the RAM slot. Check for 24 GB before booting.","در بخش رم، Pulse را نصب کن و حافظهٔ ۲۴ گیگابایتی را بررسی کن."],
	["Install the Halo GPU. Keep the model small to reduce latency.","گرافیک Halo را نصب کن. مدل کوچک زمان پاسخ را کم می‌کند."],
	["Use 10k curated samples. Stop at epoch four before accuracy falls.","۱۰ هزار نمونهٔ منتخب بگذار. قبل از افت دقت در دور چهارم توقف کن."],
	["Aim for 115 CU. Try 30k curated samples, Large and 8 epochs.","۱۱۵ توان لازم است. ۳۰ هزار نمونهٔ منتخب، مدل بزرگ و ۸ دور را امتحان کن."],
	["Build the room extension and wait for construction to finish.","در گسترش خانه فضای جدید بساز و تا پایان ساخت صبر کن."],
	["Order Rack A and place it in the new room.","رک اول را بخر و جعبه‌اش را در اتاق تازه بگذار."],
	["Wire WAN to the router and LAN to the rack.","کابل WAN را به مودم و LAN را به رک وصل کن."],
	["Buy a server, leave it on rent and wait 20 seconds.","یک سرور بخر. روی اجاره بگذار و ۲۰ ثانیه صبر کن."],
	["Buy two servers. Assign one to training and keep one on rent.","از دو سرور، یکی را به آموزش بده و دیگری را اجاره بده."],
	["Build the second room and install Rack B.","اتاق دوم را بساز و رک دوم را نصب کن."],
	["Build 16 cores, 3.2 GHz, 5 nm on socket A and install it.","۱۶ هسته، ۳٫۲ گیگاهرتز، ۵ نانومتر و سوکت A را بساز و نصب کن."],
	["Use the 16-core CPU with Prism to stay below 220 W.","با پردازندهٔ ۱۶ هسته‌ای، گرافیک Prism را برای سقف ۲۲۰ وات بگذار."],
	["Refit Halo. Train the large model with curated data.","گرافیک Halo را برگردان. مدل بزرگ را با دادهٔ منتخب آموزش بده."],
	["Assign two servers to training. Use 16 cores, Halo and Large.","دو سرور به آموزش بده. ۱۶ هسته، Halo و مدل بزرگ را انتخاب کن."]]

static func next_step(b:Business,fa:bool) -> String:
	var i:=b.story.current()
	if i==24: return "بازی آزاد • هر سفارشی را که می‌خواهی بگیر." if fa else "Sandbox • Choose any client."
	if b.remaining>0:
		if b.stressed(): return "فن کند شده. مدار فن را از ۱ تا ۶ وصل کن." if fa else "Fan fault. Route the contacts from 1 to 6."
		return "آموزش در جریان است. نمودار دقت را دنبال کن." if fa else "Training in progress. Watch the accuracy curve."
	if b.result:
		if b.result.pass: return "مدل آماده است. از مانیتور آن را تحویل بده." if fa else "The model is ready. Deliver it on the monitor."
		return b.failure(fa)
	if i<2: return objective(b,fa)
	if b.active and b.story.special<0: return "سفارش باز را آموزش بده یا از بخش سفارش‌ها پس بده." if fa else "Train the active job or return it from Jobs."
	if i==3 and b.site.gui() and b.hardware.totals(b.slots).memory>=24:
		return "مانیتور را باز کن و سفارش دوم را بگیر." if fa else "Open the monitor and take your second job."
	return LESSONS[i][int(fa)]
