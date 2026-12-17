class_name Business
extends RefCounted

var cash := 400
var sales := 0
var active := false
var connected := false
var slots := [-1,-1,-1,-1,-1,-1]
var owned := [0,1,2,3,4,5]
var cfg := [0,1,0,4]
var result := {}
var remaining := 0.0
var lab := 0
var decor := false
var hardware := Hardware.new()

func job() -> Dictionary:
	return Training.contract(sales)

func forecast() -> Dictionary:
	return Training.evaluate(hardware.totals(slots),job(),cfg)

func fit(i:int,tier:int) -> String:
	if not result.is_empty(): return "Finish this run first."
	if tier > 0 and sales < 1: return "Complete a sale to unlock."
	if tier > 1 and (lab == 0 or i not in [1,2]): return "Expand the lab to fabricate chips."
	var id := i+6*tier
	var price := 0 if id in owned else hardware.part(i,tier).price
	if price > cash-reserve(): return "Keep $%d for training."%reserve()
	if i == 1 and (slots[0]<0 or hardware.part(0,slots[0]).bus != hardware.part(i,tier).bus):
		return "Fit the matching board first."
	if i == 0 and slots[1]>=0 and slots[0]!=tier: slots[1]=-1
	if id not in owned: owned.append(id)
	cash -= price
	slots[i]=tier
	connected=false
	return ""

func plug() -> String:
	var issue := hardware.check(slots)
	connected=issue.is_empty()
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
	active=false
	result={}
	return true

func upgrade() -> bool:
	if sales<1 or lab>=2 or cash<200+reserve(): return false
	cash-=200
	lab+=1
	decor=true
	return true

func reserve() -> int:
	return 50 if sales<6 else 200
