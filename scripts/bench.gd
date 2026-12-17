class_name Bench
extends RefCounted

# Each pass raises the required percentage of the installed machine's peak.
const PHASES:=[62,78,94]
var stage:=0
var hold:=0.0
var load_pct:=50
var fan_pct:=30
var game:Business
var readout:Label
var feedback:Label
var stage_label:Label
var meter:ProgressBar
var cooling:Label
var power:Label
var clock:Label
var fan:Label
var fa:=false
var load_slider:HSlider
var fan_slider:HSlider

func sample() -> Dictionary:
	var t:=game.hardware.totals(game.slots)
	var ratio:=load_pct*.01
	var heat:=ceili(t.heat*ratio*ratio)
	var capacity:=floori(t.cooling*fan_pct*.01)
	var watts:=ceili(t.watts*(.30+.70*ratio*ratio)+fan_pct*.22)
	var need:=ceili(t.compute*PHASES[stage]/100.0)
	var limit:=mini(t.power,ceili(t.watts*(.30+.70*pow(PHASES[stage]*.01,2)))+23)
	var output:=ceili(t.compute*ratio)
	var issue:=0
	if watts>limit: issue=1
	elif heat>capacity: issue=2
	elif output<need: issue=3
	return {"issue":issue,"watts":watts,"budget":limit,"output":output,"need":need,"heat":heat,"capacity":capacity}

func advance(delta:float,issue:int) -> bool:
	hold=hold+delta if issue==0 else 0.0
	if hold<1.6: return false
	hold=0.0
	stage+=1
	return stage==PHASES.size()

func slider(ui:Node,v:Control,value:int) -> HSlider:
	var bar:=HSlider.new()
	bar.layout_direction=Control.LAYOUT_DIRECTION_LTR
	bar.min_value=10
	bar.max_value=100
	bar.value=value
	bar.custom_minimum_size.y=40
	var track:StyleBoxFlat=ui.style("314868")
	track.content_margin_top=5
	track.content_margin_bottom=5
	bar.add_theme_stylebox_override("slider",track)
	bar.add_theme_stylebox_override("grabber_area",ui.style("40cbb4"))
	v.add_child(bar)
	return bar

func render(ui:Node) -> void:
	fa=ui.prefs.fa
	var v:Control=ui.panel(608,115,630,637,28)
	ui.label(v,ui.tx("Load test","آزمون زیر بار"),28,ui.GREEN,true)
	stage_label=ui.label(v,"",18,ui.WHITE,true)
	ui.label(v,ui.tx("Balance both sliders. Hold all three targets for 1.6 s.","هر دو لغزنده را تنظیم کن و سه عدد را ۱٫۶ ثانیه سبز نگه دار."),17,ui.FADE)
	ui.line(v)
	clock=ui.label(v,"",17)
	load_slider=slider(ui,v,load_pct)
	load_slider.value_changed.connect(func(x:float)->void:load_pct=int(x))
	fan=ui.label(v,"",17)
	fan_slider=slider(ui,v,fan_pct)
	fan_slider.value_changed.connect(func(x:float)->void:fan_pct=int(x))
	ui.line(v)
	readout=ui.label(v,"",18,ui.GREEN,true)
	cooling=ui.label(v,"",18,ui.GREEN,true)
	power=ui.label(v,"",18,ui.GREEN,true)
	meter=ProgressBar.new()
	meter.custom_minimum_size.y=26
	meter.add_theme_stylebox_override("fill",ui.style("189e86"))
	v.add_child(meter)
	feedback=ui.label(v,"",17,ui.GOLD,true)
	ui.label(v,ui.tx("Passing opens the contract. Testing costs nothing.","با موفقیت، قرارداد باز می‌شود. این آزمایش رایگان است."),16,ui.FADE)
	tick(0)

func reading(l:Label,msg:String,ok:bool) -> void:
	l.text=msg
	l.add_theme_color_override("font_color",Color("56edc5" if ok else "ffb273"))

func tick(delta:float) -> bool:
	var r:=sample()
	stage_label.text=("بار %d از ۳   •   حداقل %d واحد پردازش" if fa else "Stage %d of 3   •   Deliver at least %d CU")%[stage+1,r.need]
	clock.text=("سرعت پردازش   %d%%" if fa else "Clock   %d%%")%load_pct
	fan.text=("سرعت فن   %d%%" if fa else "Fan   %d%%")%fan_pct
	reading(readout,("توان پردازش    %d / %d" if fa else "Compute    %d / %d CU")%[r.output,r.need],r.output>=r.need)
	reading(cooling,("گرما و ظرفیت خنک‌کننده    %d / %d" if fa else "Heat / cooling    %d / %d")%[r.heat,r.capacity],r.heat<=r.capacity)
	reading(power,("مصرف و سقف برق    %d / %d وات" if fa else "Power / budget    %d / %d W")%[r.watts,r.budget],r.watts<=r.budget)
	var hints:=["Stable! Hold this setting.","Over budget. Lower clock or fan speed.","Too hot. Turn up the fan.","Increase clock speed to hit the target."]
	var tips:=["پایدار است! تنظیمات را نگه دار.","برق زیاد است. سرعت پردازش یا فن را کم کن.","گرما بالاست. سرعت فن را زیاد کن.","سرعت پردازش را کمی بیشتر کن."]
	feedback.text=tips[r.issue] if fa else hints[r.issue]
	var passed:=advance(delta,r.issue)
	meter.value=hold*100/1.6
	return passed
