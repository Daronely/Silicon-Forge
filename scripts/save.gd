class_name Save
extends RefCounted

const OLD := ["cash","sales","active","connected","slots","owned","cfg","result","remaining","lab","decor"]
const KEYS := OLD+["offer","servers","income_clock","earnings","light"]
const PATH := "user://lab.json"

static func slot(n:int) -> String:
	return PATH if n==1 else "user://lab%d.json"%n

static func write(b:Business,path:String=PATH) -> bool:
	var data := {"story":b.story.pack(),"schema":3,"saved_at":Time.get_unix_time_from_system(),"site":b.site.pack(),"workers":b.workers,"designs":b.hardware.designs}
	for k in KEYS: data[k]=b.get(k)
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file: return false
	file.store_string(JSON.stringify(data))
	file.flush()
	if file.get_error()!=OK: return false
	file.close()
	return DirAccess.rename_absolute(path+".tmp",path)==OK

static func integers(v:Variant,limits:Array) -> bool:
	if not v is Array or v.size()!=limits.size(): return false
	for i in v.size():
		if typeof(v[i]) not in [TYPE_FLOAT,TYPE_INT] or v[i]<0 or v[i]>limits[i] or int(v[i])!=v[i]: return false
		v[i]=int(v[i])
	return true

static func read_into(b:Business,path:String=PATH) -> bool:
	if not FileAccess.file_exists(path): return false
	var data:Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or data.get("schema") not in [1.0,2.0,3.0]: return false
	var keys:=OLD if data.schema==1 else KEYS
	if not data.has_all(keys): return false
	var designs:Variant=data.get("designs",[])
	if not designs is Array or designs.size()>72: return false
	for spec in designs:
		if not integers(spec,[3,2,2,1]): return false
	if not integers(data.cfg,[2,2,2,8]) or data.cfg[3] not in [2,4,6,8]: return false
	if not data.slots is Array or data.slots.size()!=6 or not data.owned is Array: return false
	if not data.result is Dictionary or (data.result and not data.result.has_all(["duration","cost","memory","pass","accuracy","latency"])): return false
	for i in 6:
		if typeof(data.slots[i]) not in [TYPE_FLOAT,TYPE_INT]: return false
		var limit:int=3+designs.size() if i==1 else (3 if i==2 else 1)
		if data.slots[i]<-1 or data.slots[i]>limit: return false
	for k in ["slots","owned"]:
		data[k]=data[k].map(func(v:float)->int:return int(v))
	for k in keys:
		if k in ["slots","owned","cfg","result"]: continue
		if typeof(data[k])!=typeof(b.get(k)) and not (b.get(k) is int and data[k] is float): return false
	if data.lab<0 or data.lab>2 or data.get("light",0.0) not in [0.0,1.0,2.0] or data.sales<0: return false
	var workers:Variant=data.get("workers",0.0)
	if not workers is float or workers<0 or workers>data.get("servers",0): return false
	if data.get("offer",0)<0 or data.get("offer",0)>2: return false
	if data.get("servers",0)>2*data.lab or data.get("servers",0)<0: return false
	if data.remaining>0 and data.result.is_empty(): return false
	var site:=Site.new()
	if data.schema==3:
		if not data.get("site") is Dictionary or not site.restore(data.site): return false
	else: site.migrate(int(data.lab),data.connected)
	var story:=Campaign.new()
	if data.has("story"):
		if not story.restore(data.story) or (story.special>=0 and not data.active): return false
	elif data.sales>0:
		story.mark(2)
		story.mark(3) # Preserve legacy shop access.
	b.story=story
	b.site=site
	b.workers=int(workers)
	for k in keys: b.set(k,data[k])
	b.hardware.designs=designs
	# A legacy checkpoint may no longer meet the new hardware requirements.
	# Keep the job, release its parts and refund the interrupted attempt once.
	if b.result and story.gate(b,story.special,false):
		b.cash+=int(b.result.cost)
		b.remaining=0
		b.result={}
	if data.get("saved_at") is float:
		var elapsed:=Time.get_unix_time_from_system()-float(data.saved_at)
		if elapsed>=1: b.progress(minf(60.0,elapsed))
	return true
