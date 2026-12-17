class_name LearningCurve
extends Control

var game:Business
var scores:Array[int]=[]
var live:=false
var last:=-1

func setup(b:Business) -> void:
	game=b
	live=b.remaining>0
	custom_minimum_size.y=140
	for epoch in range(1,9):
		var cfg:=b.cfg.duplicate()
		cfg[3]=epoch
		scores.append(Training.evaluate(b.hardware.totals(b.slots),b.job(),cfg).accuracy)

func _process(_delta:float) -> void:
	if not live or game.result.is_empty(): return
	var now:=game.epochs_done()
	if now!=last:
		last=now
		queue_redraw()

func height(score:int) -> float:
	return 20+(100-score)*2.3

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("091727"))
	var limit:=height(game.job().target)
	draw_dashed_line(Vector2(5,limit),Vector2(size.x-5,limit),Color("ffb273"),1,6)
	var font:=ThemeDB.fallback_font
	var count:int=game.epochs_done() if live else game.cfg[3]
	var prev:=Vector2.ZERO
	for i in 8:
		var pos:=Vector2(28+(size.x-56)*i/7.0,height(scores[i]))
		var color:=Color("50efc4" if i<count else "687e9c")
		if i>0:
			if i<count and scores[i]<scores[i-1]: color=Color("ff8361")
			draw_line(prev,pos,color,3,true)
		draw_circle(pos,5,color)
		draw_string(font,pos+Vector2(-14,-9),"%d%%"%scores[i],HORIZONTAL_ALIGNMENT_LEFT,-1,13,color)
		draw_string(font,Vector2(pos.x-4,132),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,14,color)
		prev=pos
