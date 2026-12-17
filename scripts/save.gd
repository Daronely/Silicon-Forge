class_name Save
extends RefCounted

const KEYS := ["cash","sales","active","connected","slots","owned","cfg","result","remaining","lab","decor"]
const PATH := "user://lab.json"

static func write(b:Business,path:String=PATH) -> bool:
	var data := {"schema":1}
	for k in KEYS: data[k]=b.get(k)
	var file := FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not file: return false
	file.store_string(JSON.stringify(data))
	file.flush()
	if file.get_error()!=OK: return false
	file.close()
	return DirAccess.rename_absolute(path+".tmp",path)==OK

static func read_into(b:Business,path:String=PATH) -> bool:
	if not FileAccess.file_exists(path): return false
	var data:Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary or data.get("schema")!=1 or not data.has_all(KEYS): return false
	for k in ["slots","owned","cfg"]:
		data[k]=data[k].map(func(v:float)->int:return int(v))
	for k in KEYS: b.set(k,data[k])
	return true
