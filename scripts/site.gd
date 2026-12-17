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
# A delivered box stays BOXED until the user confirms a valid location.
var spots:=[4,1,1,0,0,0,0,0,0]
var guide:=true
var welcomed:=false
const COUNTS:=[9,2,3,2,1,3,2,1,3]

func bench_offset() -> Vector3:
	return Vector3((spots[0]%3-1)*.52,0,(position-1)*1.12)

func anchor(item:int,choice:int=-1) -> Vector3:
	var k:int=spots[item] if choice<0 else choice
	match item:
		0: return Vector3((k%3-1)*.52,0,(floori(k/3.0)-1)*1.12)
		1: return bench_offset()+Vector3(-1.82 if k==0 else 1.82,1.64,.41)
		2: return bench_offset()+Vector3((k-1)*.62,1.64,-1.46)
		3: return Vector3(2.85+k*1.18,2.44,-3.04)
		5,8: return Vector3(4.85 if item==5 else 6.53,0,-2.6+2.43*k)
		6: return bench_offset()+Vector3(-1.57 if k==0 else 1.57,1.64,1.69)
	return Vector3(4 if item==4 else 5,0,0)

func can_pick(i:int) -> bool:
	return state[i]==BOXED and allowed(i) and (i not in [1,2] or ready(0))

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
	if not can_pick(i): return false
	if i==0: place=3*place+1
	elif i in [4,7]: place=0
	return put(i,place)

func put(i:int,where:int) -> bool:
	if not can_pick(i) or where<0 or where>=COUNTS[i]: return false
	spots[i]=where
	if i==0: position=floori(where/3.0)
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
	welcomed=true
	powered=on
	cables=[true,true,true,true,true]

func pack() -> Dictionary:
	return {"spots":spots,"guide":guide,"welcomed":welcomed,"state":state,"times":times,"links":cables,"place":position,"power":powered,"legacy":legacy_gui,"jobs":db_jobs,"wait":db_wait}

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
	spots[0]=position*3+1
	if data.has("spots"):
		if not data.spots is Array or data.spots.size()!=9: return false
		for i in 9:
			var loc:Variant=data.spots[i]
			if not loc is float or loc<0 or loc>=COUNTS[i] or loc!=int(loc): return false
			spots[i]=int(loc)
		position=floori(spots[0]/3.0)
	guide=data.get("guide",true)
	welcomed=data.get("welcomed",true)
	powered=data.power
	legacy_gui=data.legacy
	db_jobs=int(data.jobs)
	db_wait=clampf(data.get("wait",0),0,10)
	return true
