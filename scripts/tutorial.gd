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
