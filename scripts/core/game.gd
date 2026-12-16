extends Node
const Stage=preload("stage.gd")
const Forest=preload("../art/forest.gd")
const Devices=preload("../input/input_manager.gd")
const Profile=preload("../save/profile.gd")
const Audio=preload("sound.gd")
const Menu=preload("../ui/menu.gd")
var steam=preload("../platform/steam_service.gd").new()
var save=Profile.new()
var cfg=save.settings
var audio=Audio.new()
var pads=Devices.new()
var ui=Menu.new()
var scene
var art
var mode="main"
var cursor=0
var level=1
var levels=[]
var stage
var stars=0
var debug=false
var locate=0.0
var hint=0.0
var info=0.0
var delay=0.0
var notice=""
var listen=false
var back_to="main"
var time=0.0
var join_from="main"
var previews=[]
const NAMES=["左移","右移","跳跃","元素技能","交互","单人切换","提示","定位","关卡信息","暂停"]
const RES=[Vector2i(1280,720),Vector2i(1600,900),Vector2i(1920,1080),Vector2i(2560,1440)]
const OPTIONS=["resolution","window","vsync","cap","quality","shadow","particles","music","fx","vibrate","power","dead","icons","mapping","language","restore","return"]
const LABEL=["分辨率","窗口模式","垂直同步","帧率限制","画质预设","阴影","粒子效果","背景音乐","音效音量","手柄震动","震动强度","摇杆死区","按键图标","手柄按键映射","游戏语言","恢复默认设置","返回"]
func _ready():
	if "--test-profile" in OS.get_cmdline_user_args(): save.path="user://test_ui.cfg"
	get_tree().auto_accept_quit=false
	save.restore()
	for i in range(1,6):
		levels.append(JSON.parse_string(FileAccess.get_file_as_string("res://resources/levels/%d.json"%i)))
	add_child(pads)
	pads.setup(cfg)
	pads.solo=cfg.solo
	pads.lost.connect(disconnected)
	add_child(audio)
	audio.setup(cfg)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(ui)
	ui.init(self)
	apply_config(true)
	title()
	print("Elemental Duo ready | ",RenderingServer.get_current_rendering_method()," | ",levels.size()," stages")

func apply_config(window=false):
	audio.volume()
	Engine.max_fps=cfg.cap
	if window and DisplayServer.get_name()!="headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if cfg.vsync else DisplayServer.VSYNC_DISABLED)
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if cfg.window==2 else DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS,cfg.window==1)
		if cfg.window!=2:
			get_window().size=RES[cfg.resolution]
			get_window().move_to_center()
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][cfg.quality]
	get_viewport().scaling_3d_scale=0.75 if cfg.quality==0 else 1.0
	if art and art.light:
		art.distant_layer.visible=cfg.quality!=0
		art.light.shadow_enabled=cfg.shadow>0
		art.light.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if cfg.shadow==2 else DirectionalLight3D.SHADOW_ORTHOGONAL
		art.sky.glow_enabled=cfg.quality>0
		art.sky.ssao_enabled=cfg.quality==2 and RenderingServer.get_current_rendering_method()=="forward_plus"
		for m in art.motes: m.visible=cfg.particles
		if stage:
			for p in stage.heroes:
				if p.visual.sparks: p.visual.sparks.visible=cfg.particles

func reset_world(obj):
	if scene:
		remove_child(scene)
		scene.queue_free()
	previews.clear()
	scene=obj
	stage=null
	add_child(scene)
	art=Forest.new()
	art.cfg=cfg

func title():
	reset_world(Node3D.new())
	var cam=Camera3D.new()
	scene.add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect=Camera3D.KEEP_WIDTH
	cam.size=15.4
	cam.rotation_degrees.x=-11
	cam.position=Vector3(7.7,1.66,0)+cam.basis.z*32
	cam.current=true
	art.forest(scene,15.4,0)
	art.ground(scene,[4.8,17.35,0],"soil",null)
	for i in 2:
		var p=art.hero(scene,i)
		p.scale=Vector3.ONE*1.89
		p.position=Vector3(9.48+2.87*i,0.035,0)
		p.animate("idle",1-i*2)
		previews.append(p)
	for j in 2:
		art.shroom(scene,Vector3(7.24+7.0*j,0,0.3),1.49+j*0.31)
		art.tuft(scene,Vector3(7.85+6.0*j,0,0.77),1.14)
	apply_config()
	change("main")

func change(next,at=0):
	mode=next
	cursor=at
	listen=false
	notice=""
	pads.clear()
	ui.glow=1.0
	ui.regions.clear()
	if mode=="play": Input.mouse_mode=Input.MOUSE_MODE_HIDDEN
	else: Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
func open_join():
	join_from=mode
	for i in 2: pads.bind(i,-1)
	change("join")
func connected():
	return pads.slots[0].device!=-1 and (pads.solo or pads.slots[1].device!=-1)
func fill():
	for i in (1 if pads.solo else 2):
		if pads.slots[i].device==-1:
			if not pads.bind(i,-2-i): pads.bind(i,-3+i)
func start():
	fill()
	pads.active=0
	reset_world(Stage.new())
	stage=scene
	art.forest(stage,levels[level-1].width,level)
	stage.init(level,art)
	stage.sound.connect(feedback)
	locate=1.35
	info=0
	hint=0
	delay=0
	apply_config()
	change("play")
	audio.play("spawn")
func disconnected(_slot):
	if stage and mode=="win":
		change("lost")
	elif stage and mode in ["play","pause","settings","mapping"] and stage.ended=="":
		change("lost")
func feedback(i,k):
	audio.play(["fire","ice"][i] if k=="skill" else k,stage.heroes[i].position if i>=0 else null)
	var power={"land":0.16,"gem":0.28,"gate":0.3,"skill":0.46,"death":0.91,"win":0.67}.get(k,0)
	if power>0:
		for j in 2:
			if i==-1 or i==j: pads.rumble(j,power,0.49 if power>0.5 else 0.11)
	if k=="death": delay=0.88
	if k=="win":
		stars=save.award(stage)
		delay=3.1 if level==5 else 1.56
		if level==5:
			var t=create_tween().set_parallel()
			t.tween_property(stage.cam,"size",25.4,2.0)
			t.tween_property(stage.cam,"position",Vector3(32.5,3.65,0)+stage.cam.basis.z*32,2.0)
			t.tween_property(art.sky,"fog_light_color",Color("ffce77"),1.6)
			t.tween_property(art.light,"light_energy",1.42,2)
			t.tween_property(art.shrine,"rotation:y",TAU,2.9)
			t.tween_property(art.shrine,"scale",Vector3.ONE*5.8,1.7)
func _physics_process(dt):
	if mode!="play": return
	if stage.ended!="":
		delay-=dt
		if delay<=0:
			if stage.ended=="win": change("win" if connected() else "lost")
			else: start()
		return
	locate-=dt
	info-=dt
	hint-=dt
	stage.tick(dt,[pads.sample(0),pads.sample(1)])
func _process(dt):
	time+=dt
	if not art: return
	for m in art.motes: m.position.y+=sin(time*1.5+m.position.x)*dt*0.34
	if previews.size():
		for i in 2:
			previews[i].rotation.z=sin(time*1.8+i*3)*0.029
	if stage and mode=="play":
		var p=stage.heroes
		var overlap=clamp(1.0-p[0].position.distance_to(p[1].position),0.0,1.0)
		for i in 2:
			p[i].visual.position.x=(2*i-1)*0.28*overlap
			p[i].visual.position.z=i*0.11*overlap

func device_name(id):
	if id==-1: return "等待加入"
	if id<0: return "键盘  A / D" if id==-2 else "键盘  ← / →"
	var name_=Input.get_joy_name(id)
	return "%d  %s"%[id+1,name_.left(20)]
func keys(k,p,x):
	return k if pads.recent<0 else (p if pads.ps() else x)
func pad_key(n):
	var b=cfg.mapping[n]
	var names=["×","○","□","△","Share","PS","Options","L3","R3","L1","R1","↑","↓","←","→"] if pads.ps() else ["A","B","X","Y","View","Guide","Menu","LS","RS","LB","RB","↑","↓","←","→"]
	return names[b] if b<names.size() else "键 %d"%b

func prompt():
	if stage.ended=="win": return "双灵唤醒了森林之心" if level==5 else ""
	if hint>0: return stage.data.hint
	if info>0: return "森林遗迹   ·   %s    /    %d 秒内完成    /    共 %d 枚水晶"%[stage.data.title,stage.data.par,stage.data.gems.size()]
	for m in stage.machines.nodes.values():
		if m.on or m.d.type not in ["freeze","wall","lever","fire","frost","duo"]: continue
		for p in stage.heroes:
			if p.position.distance_to(m.pos)>1.72: continue
			var who=0 if m.d.type in ["wall","fire"] else (1 if m.d.type in ["freeze","frost"] else p.idx)
			var controller=pads.slots[0 if pads.solo else who].device
			var key=pad_key(3) if controller>=0 else ("E" if controller==-2 else "↓")
			var use=pad_key(4) if controller>=0 else ("Q" if controller==-2 else "右 Shift")
			match m.d.type:
				"wall": return "炎灵   ·   "+key+"   融化冰墙"
				"freeze": return "霜灵   ·   "+key+"   凝结冰桥"
				"lever": return use+"   扳动拉杆，锁定石门"
				"fire","frost": return ("炎灵" if m.d.type=="fire" else "霜灵")+"   ·   "+use+"   点亮符碑"
				"duo": return "炎灵站左，霜灵站右   ·   同时激活共鸣台"
	if level==1 and stage.clock>5.0 and stage.clock<11.0: return "炎灵走岩浆，霜灵走水面   ·   跳过异色池，各自进入同色传送门"
	if pads.recent>=0:
		return "%s 跳跃      %s 技能      %s 交互      %s 提示      %s 暂停"%[pad_key(2),pad_key(3),pad_key(4),pad_key(6),pad_key(9)]+("      "+pad_key(5)+" 切换" if pads.solo else "")
	if pads.solo: return ("A D 移动    W 跳跃    E 技能    Q 交互" if pads.slots[0].device==-2 else "← → 移动    ↑ 跳跃    ↓ 技能    右 Shift 交互")+"    Tab 切换    H 提示    Esc 暂停"
	if level==1: return "炎灵  A D 移动 / W 跳跃       霜灵  ← → 移动 / ↑ 跳跃       H 提示      Esc 暂停"
	return "E / ↓  技能       Q / 右 Shift  交互       H 提示       R 重试       Esc 暂停"
func rows():
	var out=[]
	if mode=="mapping":
		for i in NAMES.size(): out.append([NAMES[i],pad_key(i)])
		return out+["恢复默认按键","返回"]
	var on=["关","开"]
	for j in LABEL.size():
		var k=OPTIONS[j]
		var v=cfg.get(k,null)
		match k:
			"resolution": v="%d × %d"%[RES[v].x,RES[v].y]
			"window": v=["窗口","无边框","全屏"][v]
			"cap": v="不限" if v==0 else str(v)+" FPS"
			"quality": v=["低","中","高"][v]
			"shadow": v=["关闭","标准","精细"][v]
			"icons": v=["自动","PlayStation","Xbox"][v]
			"music","fx","power","dead": v="%d%%"%roundi(v*100)
			"vibrate","particles","vsync": v=on[int(v)]
		out.append([LABEL[j],v] if v!=null else LABEL[j])
	return out

func adjust(dir):
	if mode=="mapping":
		if cursor<10:
			listen=true
			notice="按下新的手柄键，重复按键将交换。按圆圈或 B 取消。"
		elif cursor==10: cfg.mapping=Devices.DEFAULT.duplicate()
		else: change("settings",13)
		save.flush()
		return
	var k=OPTIONS[cursor]
	match k:
		"cap":
			var caps=[30,60,90,120,144,0]
			cfg.cap=caps[posmod(caps.find(cfg.cap)+dir,caps.size())]
		"quality","shadow","window","icons","resolution":
			cfg[k]=posmod(cfg[k]+dir,4 if k=="resolution" else 3)
			if k=="quality":
				cfg.particles=cfg.quality>0
				cfg.shadow=cfg.quality
		"vibrate","particles","vsync": cfg[k]=not cfg[k]
		"music","fx","power","dead": cfg[k]=clampf(snappedf(cfg[k]+dir*0.05,0.05),0.05 if k=="dead" else 0,0.5 if k=="dead" else 1)
		"mapping": change("mapping")
		"restore":
			for key in Profile.DEFAULT:
				if key!="solo": cfg[key]=Profile.DEFAULT.duplicate(true)[key]
		"return": change(back_to,2)
	save.flush()
	apply_config(k in ["resolution","window","vsync","restore"])

func exit_game():
	if mode=="quit": return
	change("quit")
	audio.release()
	await get_tree().create_timer(0.22).timeout
	get_tree().quit()
func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST: exit_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="play" and stage and stage.ended=="": change("pause")
func _input(e):
	if not is_node_ready() or mode=="quit": return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_F3:
		debug=not debug
		return
	if listen:
		if e is InputEventJoypadButton and e.pressed:
			var b=e.button_index
			if b not in [JOY_BUTTON_B,JOY_BUTTON_GUIDE,JOY_BUTTON_TOUCHPAD,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN]:
				var prev=cfg.mapping.find(b)
				if prev>=0: cfg.mapping[prev]=cfg.mapping[cursor]
				cfg.mapping[cursor]=b
				save.flush()
			listen=false
			notice=""
		elif e is InputEventKey and e.keycode==KEY_ESCAPE: listen=false; notice=""
		return
	if e is InputEventMouseMotion or e is InputEventMouseButton:
		for pair in ui.regions:
			if pair[0].has_point(e.position):
				if cursor!=pair[1]: select(pair[1])
				if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
					pads.recent=-1
					handle("ok",-1)
				break
		return
	var cmd=pads.route(e,mode=="play")
	if cmd!="": handle(cmd,pads.recent)
func select(at):
	cursor=at
	ui.glow=1.0
	audio.play("focus")
func handle(cmd,id):
	if mode=="play":
		if stage.ended!="": return
		match cmd:
			"pause": change("pause")
			"retry": start()
			"switch":
				if pads.solo:
					pads.active=1-pads.active
					locate=1.4
					audio.play("focus")
			"locate": locate=2.5
			"hint": hint=6 if hint<=0 else 0
			"info": info=4
		return
	if mode in ["join","lost"]:
		if cmd=="ok" and id>=0 and pads.slots[0].device!=id and pads.slots[1].device!=id:
			if pads.join(id): audio.play("ok")
			if mode=="lost" and connected(): change("win" if stage.ended=="win" else "pause")
			return
		if cmd in ["k1","k2"] and mode=="join":
			pads.join(-2 if cmd=="k1" else -3)
			return
		if cmd=="clear":
			for i in 2: pads.bind(i,-1)
			return
		if cmd=="back" and mode=="join" and id>=0:
			for i in 2:
				if pads.slots[i].device==id:
					pads.bind(i,-1)
					return
	if cmd in ["up","down"]:
		var count={"main":5,"pause":5,"levels":5,"win":3,"credits":1,"join":4,"lost":2,"mapping":12,"settings":OPTIONS.size()}[mode]
		select(posmod(cursor+(1 if cmd=="down" else -1),count))
		return
	if cmd=="back":
		audio.play("back")
		match mode:
			"settings": change(back_to,2)
			"mapping": change("settings",13)
			"pause": change("play")
			"join": change(join_from)
			"main": select(4)
			"lost": title()
			_: title()
		return
	if cmd in ["left","right"]:
		if mode=="settings": adjust(1 if cmd=="right" else -1)
		if mode!="join" or cursor!=1: return
	elif cmd not in ["ok","start"]: return
	audio.play("ok")
	match mode:
		"main":
			match cursor:
				0: level=save.unlocked; open_join()
				1: change("levels",save.unlocked-1)
				2: back_to=mode; change("settings")
				3: change("credits")
				4: exit_game()
		"levels":
			if cursor<save.unlocked: level=cursor+1; open_join()
		"join":
			match cursor:
				0: start()
				1:
					pads.solo=not pads.solo
					cfg.solo=pads.solo
					pads.bind(1,-1)
					save.flush()
				2:
					for i in 2: pads.bind(i,-1)
					select(0)
				3: change(join_from)
		"pause":
			match cursor:
				0: change("play")
				1: start()
				2: back_to=mode; change("settings")
				3: title(); change("levels",level-1)
				4: title()
		"lost":
			if cursor==0: fill(); change("win" if stage.ended=="win" else "pause")
			else: title()
		"win":
			match cursor:
				0:
					if level<5: level+=1; start()
					else: title()
				1: start()
				2: title(); change("levels",level-1)
		"credits": change("main")
		"settings","mapping": adjust(1)
