class_name Business
extends RefCounted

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
	return contract(offer)

func forecast() -> Dictionary:
	return Training.evaluate(hardware.totals(slots),job(),cfg)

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
	var r := forecast()
	if r.memory>hardware.totals(slots).memory: return "Insufficient RAM. Reduce model or data."
	if cash<r.cost: return "Insufficient funds."
	if not r.pass and cash-r.cost<reserve(): return "Reserve $%d for a qualifying run."%reserve()
	cash-=r.cost
	result=r
	remaining=r.duration
	return ""

func advance(seconds:float) -> void:
	remaining=maxf(0,remaining-seconds)

func sell() -> bool:
	if remaining>0 or not result.get("pass",false): return false
	cash+=job().reward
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
	if sales==0: return "Complete a sale to unlock."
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

func host(delta:float) -> int:
	if servers==0 or not site.linked(): return 0
	income_clock+=delta
	if workers==servers:
		income_clock=fmod(income_clock,20)
		return 0
	var paid:=floori(income_clock/20)*(servers-workers)*12
	income_clock=fmod(income_clock,20)
	cash+=paid
	earnings+=paid
	return paid

func multiplier() -> float:
	return 1.0+lab*.5+workers*.75+(0.5 if site.ready(6) else 0.0)
