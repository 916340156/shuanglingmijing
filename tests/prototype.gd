extends SceneTree
const Stage=preload("../scripts/core/stage.gd")
const Devices=preload("../scripts/input/input_manager.gd")
var bad=0
func check(ok,title):
	print("PASS " if ok else "FAIL ",title)
	if not ok: bad+=1

func _initialize():
	run.call_deferred()

func btn(id,b):
	var e=InputEventJoypadButton.new()
	e.device=id
	e.pressed=true
	e.button_index=b
	return e

func run():
	var pads=Devices.new()
	root.add_child(pads)
	pads.setup({"dead":0.2,"mapping":Devices.DEFAULT})
	pads.bind(0,4)
	check(not pads.bind(1,4),"reject duplicate pad")
	pads.bind(1,8)
	pads.route(btn(4,JOY_BUTTON_A),true)
	check(pads.sample(0)[1] and not pads.sample(1)[1],"independent pads")
	pads.clear()
	var s=Stage.new()
	root.add_child(s)
	s.init(1)
	for frame in 40:
		await physics_frame
		if frame==18:
			for id in [4,8]:
				pads.route(btn(id,JOY_BUTTON_DPAD_RIGHT),true)
				pads.route(btn(id,JOY_BUTTON_A),true)
		s.tick(1.0/60,[pads.sample(0),pads.sample(1)])
	for p in s.heroes: check(p.position.y>1.5 and p.position.x>s.data.start[p.idx]+1 and p.position.z==0,"move and jump "+str(p.idx))
	pads.solo=true
	pads.active=1
	check(pads.sample(0)[0]==0 and pads.sample(1)[0]==1,"single controller transfer")
	pads.connection(4,false)
	check(pads.slots[0].device==-1,"disconnect")
	quit(bad)
