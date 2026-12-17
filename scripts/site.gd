class_name Site
extends RefCounted

# Indexes are part of the save format.
enum Item {DESK, KIT, DISPLAY, WIFI, ROOM, RACK, PRO, ANNEX, SECOND}
const PRICES:=[80,260,100,85,200,145,185,320,210]
const DELIVERY:=[4,8,5,6,0,8,9,0,10]
const BUILD:=[6,9,4,4,14,7,8,18,9]
const LINKS:=[2,0,1,4,3]
var state:=[0,0,0,0,0,0,0,0,0]
var times:=[0.,0.,0.,0.,0.,0.,0.,0.,0.]
var cables:=[false,false,false,false,false]
var position:=1
var powered:=false
var legacy_gui:=false
var db_jobs:=0
var db_wait:=0.0
enum {NONE, SHIPPING, BOXED, BUILDING, READY}

func ready(i:int) -> bool:
	return state[i]==READY

func basic() -> bool:
	return ready(Item.DESK) and ready(Item.KIT) and ready(Item.DISPLAY)

func gui() -> bool:
	return ready(Item.PRO) or legacy_gui

func racks() -> int:
	return int(ready(Item.RACK))+int(ready(Item.SECOND))

func network() -> bool:
	return ready(Item.WIFI) and cables[3]

func linked() -> bool:
	return network() and racks()>0 and cables[4]

func required(i:int) -> bool:
	return i<3 or (i==3 and ready(Item.WIFI)) or (i==4 and racks()>0 and ready(Item.WIFI))

func wire(i:int,j:int) -> bool:
	if not basic() or i<0 or i>=5 or not required(i) or LINKS[i]!=j or cables[i]: return false
	cables[i]=true
	return true

func reserve() -> int:
	var total:=0
	for i in 3:
		if state[i]==NONE: total+=PRICES[i]
	return total

func allowed(i:int) -> bool:
	match i:
		Item.ROOM,Item.PRO: return basic()
		Item.RACK: return ready(Item.ROOM) and ready(Item.WIFI)
		Item.ANNEX: return ready(Item.RACK)
		Item.SECOND: return ready(Item.ANNEX)
	return true

func install(i:int,place:int=1) -> bool:
	if state[i]!=BOXED or not allowed(i): return false
	if i in [Item.KIT,Item.DISPLAY] and not ready(Item.DESK): return false
	if i==Item.DESK: position=clampi(place,0,2)
	state[i]=BUILDING
	times[i]=float(BUILD[i])
	return true

func order(i:int) -> void:
	state[i]=SHIPPING
	times[i]=float(DELIVERY[i])
	if DELIVERY[i]==0:
		state[i]=BOXED
		install(i)

func tick(delta:float) -> Array:
	db_wait=maxf(0,db_wait-delta)
	var done:=[]
	for i in state.size():
		if state[i] not in [SHIPPING,BUILDING]: continue
		times[i]=maxf(0,times[i]-delta)
		if times[i]<=0:
			state[i]=BOXED if state[i]==SHIPPING else READY
			done.append(i)
	return done

func migrate(level:int,on:bool) -> void:
	for i in [0,1,2,3]: state[i]=READY
	if level>0:
		state[4]=READY
		state[5]=READY
	if level>1:
		state[7]=READY
		state[8]=READY
	legacy_gui=true
	powered=on
	cables=[true,true,true,true,true]

func pack() -> Dictionary:
	return {"state":state,"times":times,"links":cables,"place":position,"power":powered,"legacy":legacy_gui,"jobs":db_jobs,"wait":db_wait}

func restore(data:Dictionary) -> bool:
	if not data.has_all(["state","times","links","place","power","legacy","jobs"]): return false
	for key in ["state","times","links"]:
		if not data[key] is Array or data[key].size()!=(5 if key=="links" else 9): return false
	for i in 9:
		if not data.state[i] is float or data.state[i]<0 or data.state[i]>READY or not data.times[i] is float or data.times[i]<0: return false
		state[i]=int(data.state[i])
		times[i]=data.times[i]
	for x in data.links:
		if not x is bool: return false
	if data.place not in [0.0,1.0,2.0] or not data.jobs is float: return false
	for key in ["power","legacy"]:
		if not data[key] is bool: return false
	cables=data.links
	position=int(data.place)
	powered=data.power
	legacy_gui=data.legacy
	db_jobs=int(data.jobs)
	db_wait=clampf(data.get("wait",0),0,10)
	return true
