class_name Tutorial
extends RefCounted

static func hint(b:Business) -> String:
	if not b.active: return "Pick up the next client brief." if b.sales==0 else "New work available. Visit Lab for upgrades."
	if b.remaining>0: return "Training in progress. Use fast forward to speed up."
	if b.result: return "Review the results in Train."
	if b.slots.has(-1): return "Choose a slot on the desk or in Rig, then install a part."
	if not b.connected: return "Check watts and heat, then connect the rig."
	return "Open Train. Match the targets with the lowest cost."
