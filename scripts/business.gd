class_name Business
extends RefCounted

var story:=Campaign.new()
var cash := 750
var site:=Site.new()
var sales := 0
var active := false
var connected := false
var slots := [-1,-1,-1,-1,-1,-1]
var owned := []
var cfg := [0,1,0,4]
var result := {}
var remaining := 0.0
var lab := 0
var decor := false
var hardware := Hardware.new()

var offer:=0
var servers:=0
var workers:=0
var income_clock:=0.0
var earnings:=0
var light:=0

func contract(choice:int) -> Dictionary:
	var j:=Training.contract(sales)
	if choice>0:
		j.task=(j.task+choice)%3
		j.client=Training.CLIENTS[(sales+choice)%6]
		j.target=mini(91,j.target+choice*2)
		j.limit=maxi(27,j.limit-choice*6)
		j.reward+=choice*85
		if choice==2 and sales>=3:
			j.target=96
			j.limit=39
			j.reward+=480
	return j

func job() -> Dictionary:
	return story.contract() if story.special>=0 else contract(offer)

func forecast() -> Dictionary:
	var t:=hardware.totals(slots)
	var r:=Training.evaluate(t,job(),cfg)
	var heavy:=story.special in [11,12,13,21,22,23] or (offer==2 and sales>=3 and story.special<0)
	if heavy:
		# Large datasets saturate the starter PC. Keep energy billing independent of wall time.
		r.duration=ceilf(r.duration*clampf(270.0/maxf(30,t.compute),1.25,5.0))
	if sales>0 or heavy:
		r.duration=ceilf(r.duration*[.65,1.0,1.45][story.difficulty])
	r.pass=r.pass and story.requirement(self,false).is_empty()
	return r

func failure(fa:bool) -> String:
	var r:=forecast() if not result else result
	if r.memory>hardware.totals(slots).memory:
		return ("رم کافی نیست. مدل کوچک‌تر یا رم بیشتر انتخاب کن." if fa else "Not enough RAM. Shrink the model or add memory.")
	var rule:=story.requirement(self,fa)
	if rule: return rule
	if r.accuracy<job().target:
		if cfg[3]>cfg[0]*2+4: return "بیش‌برازش! دورها را کم کن یا داده اضافه کن." if fa else "Overfitting! Lower epochs or add data."
		return "دقت کم است. کیفیت داده و تعداد نمونه را بالا ببر." if fa else "Accuracy too low. Improve data quality or size."
	if r.latency>job().limit:
		return "پاسخ کند است. پردازندهٔ سریع‌تر یا مدل سبک‌تر لازم است." if fa else "Response too slow. Upgrade compute or shrink the model."
	return ""

func accept(choice:int,fa:bool) -> String:
	if active or not connected or choice not in [0,1,2]: return "Unavailable"
	var reason:=story.gate(self,-1,fa)
	if reason: return reason
	if sales==0 and choice!=0: return "اول سفارش نیکا را بگیر." if fa else "Start with Nika’s forecast."
	offer=choice
	active=true
	return ""

func begin_story(i:int) -> bool:
	if active or not connected or i!=story.current() or i not in Campaign.JOBS: return false
	if story.gate(self,i,false): return false
	story.special=i
	active=true
	offer=0
	return true

func cancel() -> void:
	if result: return
	active=false
	story.special=-1

func stressed() -> bool:
	return remaining>0 and result.get("fault",false) and not result.get("fixed",false) and remaining<=result.duration*.75

func clock_rate() -> float:
	return multiplier()*(.45 if stressed() else (2.0 if result.get("fixed",false) else 1.0))

func can_repair() -> bool:
	return cash<reserve()+(350 if sales else 0)

func repair() -> void:
	if remaining>0:
		result.fixed=true
	elif can_repair():
		cash+=45

func fit(i:int,tier:int) -> String:
	if not site.ready(1): return "Install the PC first."
	if not result.is_empty(): return "Finish this run first."
	if tier in [1,2,3] and sales < 1: return "Complete a sale to unlock."
	if tier in [2,3] and (lab == 0 or i not in [1,2]): return "Expand the lab to fabricate chips."
	var id := i+6*tier
	if tier>=4 and (i!=1 or id not in owned): return "Unknown chip."
	var price := 0 if id in owned else hardware.part(i,tier).price
	if price > 0 and price > cash-reserve(): return "Keep $%d for training."%reserve()
	if i == 1 and (slots[0]<0 or hardware.part(0,slots[0]).bus != hardware.part(i,tier).bus):
		return "Fit the matching board first."
	if i == 0 and slots[1]>=0 and slots[0]!=tier: slots[1]=-1
	if id not in owned: owned.append(id)
	cash -= price
	slots[i]=tier
	connected=false
	site.powered=false
	return ""

func plug() -> String:
	if not site.basic(): return "Install the PC first."
	var issue := hardware.check(slots)
	if issue.is_empty() and not (site.cables[0] and site.cables[1] and site.cables[2]):
		issue="Missing cables."
	connected=issue.is_empty()
	site.powered=connected
	return issue

func start() -> String:
	if not active or not connected or not result.is_empty(): return "Accept a job and connect the rig."
	var lock:=story.gate(self,story.special,false)
	if lock: return lock
	var r := forecast()
	if r.memory>hardware.totals(slots).memory: return "Insufficient RAM. Reduce model or data."
	if cash<r.cost: return "Insufficient funds."
	if not r.pass and cash-r.cost<reserve(): return "Reserve $%d for a qualifying run."%reserve()
	cash-=r.cost
	result=r
	var t:=hardware.totals(slots)
	result.fault=r.duration>=20 and (story.difficulty==2 or (story.difficulty==1 and (t.heat>.8*t.cooling or t.watts>.85*t.power)))
	remaining=r.duration
	return ""

func advance(seconds:float) -> void:
	remaining=maxf(0,remaining-seconds)

func sell() -> bool:
	if not active or not connected or remaining>0 or not result.get("pass",false): return false
	if story.requirement(self,false): return false
	if story.special>=0: story.mark(story.special)
	elif offer==0 and sales==0: story.mark(2)
	elif story.chapter in [1,2,3,4]: story.commissions|=1<<story.chapter
	cash+=job().reward
	story.special=-1
	sales+=1
	offer=0
	active=false
	result={}
	return true

func reserve() -> int:
	return site.reserve()+(75 if sales<6 else 200)

func order(i:int) -> String:
	if site.state[i]!=Site.NONE: return "Already owned."
	if not site.allowed(i): return "Missing prerequisite."
	var left:=cash-int(Site.PRICES[i])
	if left<reserve()-(int(Site.PRICES[i]) if i<3 else 0): return "Insufficient funds."
	cash=left
	site.order(i)
	return ""

func progress(delta:float) -> Array:
	var done:=site.tick(delta)
	for i in done:
		if not site.ready(i): continue
		match i:
			Site.Item.KIT:
				for k in 6:
					if not owned.has(k): owned.append(k)
					slots[k]=0
			Site.Item.PRO:
				if 9 not in owned: owned.append(9)
				slots[3]=1
			Site.Item.ROOM, Site.Item.ANNEX:
				lab+=1
				decor=true
	return done

func database_query(column:String) -> String:
	if not connected: return "Power on first."
	if not site.network(): return "Connect Wi-Fi."
	if site.db_wait>0: return "Busy"
	if database_left()==0: return "Quota"
	var result_set:=OrderDatabase.execute(site.db_jobs,column)
	if result_set.is_empty(): return "Wrong index."
	site.db_wait=8.0
	var fee:=15+(site.racks()*10 if site.linked() else 0)
	cash+=fee
	site.db_jobs+=1
	return "INDEX HIT   %d -> %d rows    +$%d"%[result_set.scanned,result_set.matches,fee]

func fabricate(spec:Array) -> String:
	if hardware.designs.has(spec): return "Already owned."
	if spec[0]==3 and sales<2: return "Deliver two jobs first."
	if spec[2]==2 and lab==0: return "Expand your lab first."
	var p:=Hardware.design(spec)
	if cash-(p.price+20)<reserve(): return "Insufficient funds."
	cash-=p.price+20
	owned.append(1+6*(4+hardware.designs.size()))
	hardware.designs.append(spec.duplicate())
	return ""

func buy(i:int) -> String:
	if not story.done(3): return "Upgrade and make two sales."
	if owned.has(i+6): return "Already owned."
	var cost:=hardware.part(i,1).price
	if cash-cost<reserve(): return "Insufficient funds."
	cash-=cost
	owned.append(i+6)
	return ""

func add_server() -> String:
	if not site.linked(): return "Connect rack."
	if servers>=site.racks()*2: return "Expand your lab first."
	if cash-250<reserve(): return "Insufficient funds."
	servers+=1
	cash-=250
	return ""

func database_left() -> int:
	return -1 if story.chapter==5 else maxi(0,(story.chapter+1)*3-site.db_jobs)

func rental_left() -> int:
	return -1 if story.chapter==5 else maxi(0,(story.chapter+1)*240-earnings)

func host(delta:float) -> int:
	if servers==0 or not site.linked(): return 0
	income_clock+=delta
	if workers==servers:
		income_clock=fmod(income_clock,20)
		return 0
	var paid:=floori(income_clock/20)*(servers-workers)*12
	income_clock=fmod(income_clock,20)
	if rental_left()>=0: paid=mini(paid,rental_left())
	cash+=paid
	earnings+=paid
	return paid

func multiplier() -> float:
	return 1.0+lab*.5+workers*.75+(0.5 if site.ready(6) else 0.0)

func epochs_done() -> int:
	if result.is_empty(): return 0
	return floori(cfg[3]*(1.0-remaining/maxf(1,result.duration)))

func stop_early() -> bool:
	if remaining<=0 or epochs_done()<2: return false
	var checkpoint:=epochs_done() - epochs_done()%2
	var paid:int=result.cost
	cfg[3]=checkpoint
	result=forecast()
	result.cost=paid
	remaining=0
	return true
