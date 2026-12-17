class_name Training
extends RefCounted

const TASKS := ["Demand prediction","Text classification","Image classification"]
const CLIENTS := ["Orchid Supply","Relay Mail","Lumen Optics","Kite Freight","Atlas Press","Vela Robotics"]
static func contract(n:int) -> Dictionary:
	var task := n%3
	var rank := mini(4,floori(n/3.0))
	return {"client":CLIENTS[n%6],"task":task,"target":76+rank*3+task,"limit":65-rank*8,"reward":320+task*65+rank*130}

static func evaluate(t:Dictionary, job:Dictionary, cfg:Array) -> Dictionary:
	var size:int = cfg[0]+1
	var quality:int = cfg[1]
	var model:int = cfg[2]+1
	var epochs:int = cfg[3]
	var work:float = 1.0+0.25*job.task
	var memory:int = model*3+size+job.task
	var rate:float = maxf(1,t.compute*0.75+t.bandwidth*0.5)
	var duration := ceilf(65*work*size*model*epochs/rate)
	var cost := ceili(duration*t.watts/400.0)+quality*12
	var score:float = 55+6*quality+5*log(size+1)+7*log(model+1)+18*(1-exp(-epochs/2.5))-maxi(0,epochs-size*2-2)*2-job.task
	var latency := ceili(850*work*model/rate)
	var accuracy := mini(99,floori(score))
	return {"memory":memory,"duration":duration,"cost":cost,"accuracy":accuracy,"latency":latency,"pass":accuracy>=job.target and latency<=job.limit}
