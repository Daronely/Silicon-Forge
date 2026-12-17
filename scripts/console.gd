class_name ForgeConsole
extends RefCounted

# Only these game commands can run. Text never reaches the host shell.
static func run(b:Business,raw:String,fa:bool) -> String:
	var cmd:=raw.strip_edges().to_lower()
	var args:=cmd.split(" ",false)
	if args.is_empty(): return ""
	if not b.connected: return "POWER OFF"
	match args[0]:
		"help": return "jobs   accept 1..3   train   tune   sell   status   shop   db   clear"
		"status":
			var t:=b.hardware.totals(b.slots)
			return "%d CU    %d GB    %d W    %s    $%d"%[t.compute,t.memory,t.watts,"ONLINE" if b.site.network() else "LOCAL",b.cash]
		"jobs":
			var reason:=b.story.gate(b,-1,fa)
			if reason: return reason
			var listing:=""
			for i in (1 if b.sales==0 else 3):
				var j:=b.contract(i)
				listing+="%d  %-16s   %d%%   %d ms   $%d\n"%[i+1,j.client,j.target,j.limit,j.reward]
			return listing.strip_edges()
		"accept":
			if b.active: return "Job active. Use train or cancel."
			if args.size()!=2 or args[1] not in ["1","2","3"]: return "Usage: accept 1"
			var issue:=b.accept(int(args[1])-1,fa)
			if issue: return issue
			return "OK  %s  /  $%d"%[b.job().client,b.job().reward]
		"cancel":
			if b.result: return "Run pending. Use sell or discard."
			b.cancel()
			return "OK"
		"tune":
			if b.result: return "Finish this run first."
			if args.size()==5:
				if args[1] not in ["1","2","3"] or args[2] not in ["0","1","2"] or args[3] not in ["1","2","3"] or args[4] not in ["2","4","6","8"]:
					return "tune DATA[1-3] QUALITY[0-2] MODEL[1-3] EPOCHS[2/4/6/8]"
				b.cfg=[int(args[1])-1,int(args[2]),int(args[3])-1,int(args[4])]
			else: b.cfg=[2,2,0,6] if b.cfg!=[2,2,0,6] else [0,1,0,4]
			return "SET  %dk   Q%d   M%d   %d epochs"%[(b.cfg[0]+1)*10,b.cfg[1],b.cfg[2]+1,b.cfg[3]]
		"train":
			if not b.active: return "ابتدا سفارش را بپذیر." if fa else "Run accept 1 first."
			if b.result: return "Run already exists."
			var error:=b.start()
			return ("رم یا بودجه کافی نیست." if fa else error) if error else "RUNNING  /  -$%d"%b.result.cost
		"sell":
			var fee:int=b.job().reward
			if not b.sell(): return "هنوز مدل آماده تحویل نیست." if fa else "No qualifying model yet."
			return "SOLD   +$%d"%fee
		"discard":
			if b.remaining>0 or b.result.is_empty() or b.result.pass: return "No failed run."
			b.result={}
			return "OK"
		"db":
			if not b.site.network(): return "اول مودم را نصب و وصل کن." if fa else "Connect the router first."
			var q:=OrderDatabase.request(b.site.db_jobs)
			return "SELECT * FROM orders WHERE %s = %d;    [%d rows]"%[q.key,q.value,q.rows]
		"index":
			if not b.site.network(): return "OFFLINE"
			if args.size()!=2: return "index region | client | sku"
			if b.site.db_wait>0: return "WAIT   %ds"%ceili(b.site.db_wait)
			return b.database_query(args[1])
		"clear": return ""
	return "Unknown command. Type help."
