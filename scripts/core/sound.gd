extends Node
var tracks={}
var bank=[]
var last={}
var loops=[]
var cfg
func setup(config):
	cfg=config
	for k in ["wind","grove","ok","back","jump","step","gem","land","use","ice","fire","gate","death","spawn","win","focus"]:
		tracks[k]=load("res://assets/audio/"+k+".ogg")
	for k in ["wind","grove"]:
		var a=AudioStreamPlayer.new()
		add_child(a)
		a.stream=tracks[k]
		a.stream.loop=true
		loops.append(a)
		if DisplayServer.get_name()!="headless": a.play()
	for i in 10:
		var a=AudioStreamPlayer.new() if i<3 else AudioStreamPlayer3D.new()
		if i>=3:
			a.attenuation_model=AudioStreamPlayer3D.ATTENUATION_DISABLED
			a.panning_strength=0.66
		add_child(a)
		bank.append(a)
	volume()

func volume():
	loops[0].volume_db=linear_to_db(cfg.fx*0.37)
	loops[1].volume_db=linear_to_db(cfg.music*0.51)

func play(k,position3=null):
	if DisplayServer.get_name()=="headless" or not tracks.has(k) or Time.get_ticks_msec()-last.get(k,-100)<55: return
	last[k]=Time.get_ticks_msec()
	for a in bank:
		if (a is AudioStreamPlayer3D)!=(position3!=null) or a.playing: continue
		if position3!=null: a.position=position3
		a.stream=tracks[k]
		a.volume_db=linear_to_db(cfg.fx*(0.43 if k=="focus" else 0.84))
		a.pitch_scale=randf_range(0.93,1.07) if k in ["step","jump","land"] else 1.0
		a.play()
		break

func release():
	for a in loops+bank:
		a.stop()
		a.stream=null
	tracks.clear()
