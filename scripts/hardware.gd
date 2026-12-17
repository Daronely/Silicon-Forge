class_name Hardware
extends RefCounted

const SLOTS := ["Board","CPU","GPU","RAM","Power","Cooler"]
var parts: Array[Part] = []

func _init() -> void:
	for i in 12:
		parts.append(load("res://resources/part%d.tres" % i))

func part(slot:int, tier:int) -> Part:
	var p := parts[slot + 6 * mini(1,tier)]
	if tier < 2:
		return p
	var custom:Part = p.duplicate()
	var ratio := 0.8 if tier == 2 else 1.2
	custom.title += " Eco" if tier == 2 else " X"
	custom.compute = roundi(p.compute*ratio)
	custom.watts = roundi(p.watts*ratio*ratio)
	custom.heat = roundi(p.heat*ratio*ratio)
	custom.price = p.fabrication + (40 if tier == 3 else 0)
	return custom

func totals(slots:Array) -> Dictionary:
	var t := { "compute":0,"memory":0,"bandwidth":0,"watts":0,"heat":0,"power":0,"cooling":0 }
	for i in 6:
		if slots[i] < 0:
			continue
		var p := part(i,slots[i])
		for key in ["compute","memory","bandwidth","watts","heat"]:
			t[key] += p.get(key)
		if i == 4: t.power = p.capacity
		if i == 5: t.cooling = p.capacity
	return t

func check(slots:Array) -> String:
	if slots.has(-1): return "Fill all six slots."
	if part(0,slots[0]).bus != part(1,slots[1]).bus: return "CPU socket mismatch. Match board and CPU."
	var t := totals(slots)
	if t.watts > t.power: return "Power overload. Fit a larger PSU."
	if t.heat > t.cooling: return "Thermal limit. Upgrade cooling."
	return ""
