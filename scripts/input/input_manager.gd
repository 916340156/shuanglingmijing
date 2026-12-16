extends Node
const PlayerInput=preload("player_input.gd")
const ACTIONS=["left","right","jump","skill","use","switch","hint","locate","info","pause"]
const DEFAULT=[JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_A,JOY_BUTTON_X,JOY_BUTTON_Y,JOY_BUTTON_RIGHT_STICK,JOY_BUTTON_LEFT_SHOULDER,JOY_BUTTON_RIGHT_SHOULDER,JOY_BUTTON_BACK,JOY_BUTTON_START]
const KEYS=[[KEY_A,KEY_D,KEY_W,KEY_E,KEY_Q],[KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_SHIFT]]
const REST=[0.0,false,false,false,false]
var slots=[PlayerInput.new(),PlayerInput.new()]
var solo=false
var active=0
var cfg
var recent=-1
var last_id=-1
var last_join=-1000
var axis_nav={}
var last_menu={}
signal lost(slot)

func setup(settings):
	cfg=settings
	for i in 2:
		for k in 5:
			var tag="spirit%d_%s"%[i,ACTIONS[k]]
			if not InputMap.has_action(tag):
				InputMap.add_action(tag)
				var key=InputEventKey.new()
				key.keycode=KEYS[i][k]
				InputMap.action_add_event(tag,key)
	Input.joy_connection_changed.connect(connection)

func connection(id,on):
	if not on:
		for axis in 2: axis_nav.erase(str(id)+"_"+str(axis))
		for i in 2:
			if slots[i].device==id:
				bind(i,-1)
				lost.emit(i)

func bind(i,id):
	if id!=-1 and slots[1-i].device==id:
		return false
	slots[i].device=id
	slots[i].clear()
	if id>=0 and Input.get_connected_joypads().has(id) and Input.has_joy_light(id):
		Input.set_joy_light(id,[Color.ORANGE_RED,Color.DEEP_SKY_BLUE][i])
	return true

func join(id):
	var now=Time.get_ticks_msec()
	if id>=0 and last_id>=0 and last_id!=id and now-last_join<120:
		return false
	last_join=now
	last_id=id
	for i in (1 if solo else 2):
		if slots[i].device==-1:
			return bind(i,id)
	return false

func clear():
	for s in slots:
		s.clear()

func sample(i):
	if solo and active!=i:
		return REST
	return slots[0 if solo else i].read(cfg.dead)

func rumble(i,strength,duration=0.13):
	var id=slots[0 if solo else i].device
	if id>=0 and cfg.vibrate and Input.get_connected_joypads().has(id) and Input.has_joy_vibration(id):
		Input.start_joy_vibration(id,strength*cfg.power,strength*cfg.power*0.7,duration)

func ps():
	var pad=Input.get_joy_name(recent).to_lower() if recent>=0 and Input.get_connected_joypads().has(recent) else ""
	return cfg.icons==1 or (cfg.icons==0 and ("dualsense" in pad or "ps5" in pad or "playstation" in pad or "sony" in pad))

func menu_event(device,cmd):
	if cmd=="": return ""
	var now=Time.get_ticks_msec()
	var prev=last_menu.get(cmd,[-1,-1000])
	if device!=prev[0] and now-prev[1]<85:
		return ""
	last_menu[cmd]=[device,now]
	return cmd

func route(e,play):
	var down=e.is_pressed()
	if e is InputEventKey:
		if e.echo: return ""
		recent=-1
		var k=e.keycode
		if play:
			for s in slots:
				if s.device in [-2,-3]:
					for j in 5:
						if e.is_action("spirit%d_%s"%[-2-s.device,ACTIONS[j]]):
							s.put(ACTIONS[j],down)
			if not down: return ""
			return {KEY_R:"retry",KEY_ESCAPE:"pause",KEY_TAB:"switch",KEY_H:"hint",KEY_I:"info",KEY_SPACE:"locate"}.get(k,"")
		if not down: return ""
		return {KEY_ESCAPE:"back",KEY_ENTER:"ok",KEY_SPACE:"ok",KEY_UP:"up",KEY_DOWN:"down",KEY_LEFT:"left",KEY_RIGHT:"right",KEY_W:"up",KEY_S:"down",KEY_A:"left",KEY_D:"right",KEY_Q:"k1",KEY_SHIFT:"k2",KEY_BACKSPACE:"clear"}.get(k,"")
	if not (e is InputEventJoypadButton or e is InputEventJoypadMotion): return ""
	var owner=null
	for s in slots:
		if s.device==e.device: owner=s
	if play and owner==null: return ""
	if e is InputEventJoypadMotion:
		if e.axis>1: return ""
		if play and e.axis==0: owner.axis=e.axis_value
		var key=str(e.device)+"_"+str(e.axis)
		if abs(e.axis_value)<0.35: axis_nav[key]=false
		if abs(e.axis_value)<0.62 or axis_nav.get(key,false): return ""
		axis_nav[key]=true
		recent=e.device
		if not play: return menu_event(e.device,[["left","right"],["up","down"]][e.axis][int(e.axis_value>0)])
		return ""
	recent=e.device
	var b=e.button_index
	if play:
		if b==JOY_BUTTON_TOUCHPAD: return "info" if down else ""
		var n=cfg.mapping.find(b)
		if n>=0:
			owner.put(ACTIONS[n],down)
			if down and n>=5: return ACTIONS[n]
		return ""
	if not down: return ""
	return menu_event(e.device,{JOY_BUTTON_A:"ok",JOY_BUTTON_B:"back",JOY_BUTTON_DPAD_LEFT:"left",JOY_BUTTON_DPAD_RIGHT:"right",JOY_BUTTON_DPAD_UP:"up",JOY_BUTTON_DPAD_DOWN:"down",JOY_BUTTON_Y:"clear",JOY_BUTTON_START:"start"}.get(b,""))
