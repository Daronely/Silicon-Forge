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
	var en:=["Click the monitor to choose a client.","Training now. Open Train to speed up.","Check your results on the monitor.","Open the case and install the six parts.","Connect the power and cooling in the case.","Open Train and match the client targets."]
	var f:=["برای انتخاب سفارش روی مانیتور بزن.","برای افزایش سرعت، بخش آموزش را باز کن.","نتیجه را روی مانیتور بررسی کن.","کیس را باز کن و شش قطعه را نصب کن.","در کیس، برق و خنک‌کننده را وصل کن.","در بخش آموزش به هدف‌های مشتری برس."]
	return f[step(b)] if fa else en[step(b)]
