extends SceneTree
var game
var bad=0
func check(ok,title):
	print("PASS " if ok else "FAIL ",title)
	if not ok: bad+=1
func _initialize(): run.call_deferred()
func press(id,b,on=true):
	var e=InputEventJoypadButton.new()
	e.device=id
	e.pressed=on
	e.button_index=b
	game._input(e)
func key(b,on=true):
	var e=InputEventKey.new()
	e.keycode=b
	e.pressed=on
	game._input(e)
func frames(n):
	for j in n: await physics_frame
func run():
	game=preload("../scenes/Main.tscn").instantiate()
	root.add_child(game)
	game.save.path="user://flow_test.cfg"
	game.save.unlocked=1
	game.save.results={}
	game.pads.solo=false
	game.cfg.mapping=game.Devices.DEFAULT.duplicate()
	await frames(4)
	press(2,JOY_BUTTON_A)
	press(2,JOY_BUTTON_A)
	game.pads.last_join-=200
	game.pads.last_menu.clear()
	press(3,JOY_BUTTON_A)
	press(3,JOY_BUTTON_A)
	check(game.mode=="play" and game.pads.slots[1].device==3,"join and launch via simulated gamepads")
	await frames(20)
	press(2,JOY_BUTTON_START)
	var moment=game.stage.clock
	await frames(20)
	check(game.mode=="pause" and moment==game.stage.clock,"pause freezes clock")
	press(3,JOY_BUTTON_B)
	check(game.mode=="play","resume")
	game.pads.connection(3,false)
	check(game.mode=="lost","disconnect pauses")
	game.pads.last_join-=200
	game.pads.last_menu.clear()
	press(6,JOY_BUTTON_A)
	press(6,JOY_BUTTON_A)
	check(game.pads.slots[1].device==6 and game.mode=="play","rebind new id")
	var s=game.stage
	s.heroes[0].position=Vector3(6,0.03,0)
	s.heroes[1].position=Vector3(12,0.03,0)
	await frames(15)
	check(s.ended=="" and s.counts==[1,1],"safe elements and matching gems")
	s.heroes[0].position.x=12
	await frames(8)
	check(s.ended=="death","fire dies in water")
	await frames(65)
	check(game.stage!=s and game.stage.counts==[0,0],"both restart cleanly")
	game.stage.heroes[1].position=Vector3(6,0.03,0)
	await frames(8)
	check(game.stage.ended=="death","frost dies in lava")
	await frames(65)
	game.stage.heroes[0].position=Vector3(19.4,0.62,0)
	await frames(12)
	check(game.stage.ended=="","one exit insufficient")
	game.stage.heroes[1].position=Vector3(21.6,0.62,0)
	await frames(120)
	check(game.mode=="win" and game.stars==2,"win and timed star")
	var profile=game.Profile.new()
	profile.path="user://flow_test.cfg"
	profile.restore()
	check(profile.unlocked==2 and profile.results[1][0]==2,"save reload")
	press(2,JOY_BUTTON_A)
	await frames(10)
	check(game.level==2 and game.mode=="play","next level")
	game.stage.heroes[1].position=Vector3(13.3,0.02,0)
	await frames(7)
	check(game.stage.ended=="death","poison")
	await frames(65)
	game.pads.bind(0,-2)
	game.pads.bind(1,-3)
	key(KEY_D)
	key(KEY_UP)
	await frames(17)
	check(game.stage.heroes[0].position.x>2 and game.stage.heroes[1].position.y>1.1,"keyboard D and Up independent")
	key(KEY_D,false)
	key(KEY_UP,false)
	key(KEY_SHIFT)
	check(game.pads.sample(1)[4],"shift interaction")
	key(KEY_ESCAPE)
	press(2,JOY_BUTTON_DPAD_DOWN)
	press(2,JOY_BUTTON_DPAD_DOWN)
	press(2,JOY_BUTTON_A)
	check(game.mode=="settings","pad enters settings")
	for j in 13: press(2,JOY_BUTTON_DPAD_DOWN)
	press(2,JOY_BUTTON_A)
	press(2,JOY_BUTTON_DPAD_DOWN)
	press(2,JOY_BUTTON_DPAD_DOWN)
	press(2,JOY_BUTTON_A)
	press(2,JOY_BUTTON_X)
	check(game.cfg.mapping[2]==JOY_BUTTON_X and game.cfg.mapping[3]==JOY_BUTTON_A,"rebind swaps button")
	press(2,JOY_BUTTON_B)
	press(2,JOY_BUTTON_B)
	press(2,JOY_BUTTON_B)
	check(game.mode=="play","pad exits menus")
	for j in 6:
		game.level=4
		game.start()
		await frames(5)
		var bridge=game.stage.machines.nodes.bridge
		check(not bridge.on and bridge.b.collision_layer==0,"ice reset "+str(j))
		game.stage.heroes[1].position=Vector3(4.7,0.03,0)
		key(KEY_DOWN)
		await frames(4)
		key(KEY_DOWN,false)
		check(bridge.on and bridge.b.collision_layer==1,"freeze "+str(j))
		if j==0: moment=Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
	check(abs(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)-moment)<4,"bounded tree after restart")
	game.audio.release()
	print("Failures: ",bad)
	quit(bad)
