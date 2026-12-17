class_name OrderDatabase
extends RefCounted

const COLUMNS:=["region","client","sku"]

static func request(job:int) -> Dictionary:
	var key:String=COLUMNS[(job+floori(job/4.0))%3]
	var value:int=(job*7+3)%[8,32,64][COLUMNS.find(key)]
	var rows:=512+128*mini(12,job)
	return {"key":key,"value":value,"rows":rows}

# Generate a local batch, build a hash index and read only the matching bucket.
static func execute(job:int,column:String) -> Dictionary:
	var query:=request(job)
	if column!=query.key: return {}
	var index:Dictionary={}
	for i in query.rows:
		var row:={"region":i%8,"client":(i*17+3)%32,"sku":(i*37+11)%64}
		var key:int=row[column]
		if not index.has(key): index[key]=[]
		index[key].append(i)
	return {"scanned":query.rows,"matches":index[query.value].size()}
