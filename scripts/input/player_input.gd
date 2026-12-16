extends RefCounted

var device = -1
var held = {}
var tapped = {}
var axis = 0.0

func put(action,down):
	if down and not held.get(action,false):
		tapped[action]=true
	held[action]=down

func read(dead):
	var dx=float(held.get("right",false))-float(held.get("left",false))
	if dx==0 and abs(axis)>dead:
		dx=sign(axis)*(abs(axis)-dead)/(1-dead)
	var result=[dx,tapped.has("jump"),held.get("jump",false),tapped.has("skill"),tapped.has("use")]
	tapped.clear()
	return result

func clear():
	held.clear()
	tapped.clear()
	axis=0.0
