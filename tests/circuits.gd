extends SceneTree
const Stage=preload("../scripts/core/stage.gd")
const Devices=preload("../scripts/input/input_manager.gd")
const REST=Devices.REST
const CAST=[0,false,false,true,false]
const USE=[0,false,false,false,true]
var errors=0
var s
func check(ok,title):
	print("PASS " if ok else "FAIL ",title)
	if not ok: errors+=1
func _initialize(): run.call_deferred()
func test_stage(n,x,y):
	if s: s.queue_free()
	s=Stage.new()
	root.add_child(s)
	s.init(n)
	s.heroes[0].position.x=x
	s.heroes[1].position.x=y
	for j in 15:
		await physics_frame
		s.tick(1.0/60,[REST,REST])
	return s.machines.nodes
func run():
	var devices=Devices.new()
	root.add_child(devices)
	devices.setup({"dead":0.2,"mapping":Devices.DEFAULT})
	check(devices.menu_event(1,"ok")=="ok" and devices.menu_event(2,"ok")=="","suppress simultaneous mirror commands")
	devices.bind(0,1)
	devices.bind(1,-3)
	var axis=InputEventJoypadMotion.new()
	axis.device=1
	axis.axis=JOY_AXIS_LEFT_X
	axis.axis_value=0.13
	devices.route(axis,true)
	check(devices.sample(0)[0]==0,"dead zone")
	axis.axis_value=0.92
	devices.route(axis,true)
	var key=InputEventKey.new()
	key.keycode=KEY_UP
	key.pressed=true
	devices.route(key,true)
	check(devices.sample(0)[0]>0.8 and devices.sample(1)[1],"mixed keyboard and pad")
	var m=await test_stage(2,5.3,7.7)
	check(m.door.on,"pressure opens gate")
	s.heroes[0].position.x=2
	s.heroes[1].position.x=7.7
	for j in 6:
		await physics_frame
		s.tick(1.0/60,[REST,REST])
	check(m.door.on,"no crushing at door")
	s.heroes[1].position.x=9.9
	s.machines.update(0.02,[REST,REST])
	check(not m.door.on,"door closes after clearing")
	s.machines.update(0.02,[REST,USE])
	check(m.door.on,"lever reopens")
	m=await test_stage(4,4.8,14.2)
	s.machines.update(0.02,[CAST,CAST])
	check(not m.bridge.on and not m.ice.on,"wrong-element skills rejected")
	s.heroes[0].position.x=14
	s.heroes[1].position.x=4.9
	s.machines.update(0.02,[CAST,CAST])
	check(m.bridge.on and m.ice.on,"correct elements activate")
	s.heroes[0].position.x=17.5
	s.heroes[1].position.x=19.7
	s.machines.update(0.02,[USE,REST])
	check(not m.door.on,"one rune insufficient")
	s.machines.update(0.02,[REST,USE])
	check(m.door.on,"both runes required")
	m=await test_stage(5,2,4)
	s.heroes[0].position=Vector3(33.51,1.6,0)
	s.heroes[1].position=Vector3(32.19,1.6,0)
	s.machines.update(0.02,[REST,REST])
	check(not m.duo.on,"resonance rejects reversed positions")
	s.heroes.reverse()
	s.machines.update(0.02,[REST,REST])
	check(m.duo.on and m.inner.on,"resonance latches")
	quit(errors)
