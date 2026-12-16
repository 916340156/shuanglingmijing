extends Node3D
var body
var feet=[]
var hands=[]
var eyes=[]
var pose="idle"
var dir=0
var timer=0.0
var tree
var sparks
var blink=2.5
var halo
var menu=false
func make(k,i,particles):
	timer=0.61*i
	body=k.group(self)
	body.name="Doll"
	var bright=["ff8530","60e7ff"][i]
	var dark=["d83920","2369c7"][i]
	var tip=["ffce45","a1faff"][i]
	var scarf=["8c2929","4841a2"][i]
	var face=["fff3bd","ebffff"][i]
	k.ball(body,Vector3(0,0.49,0),Vector3(0.66,0.7,0.57),bright,0.1,24)
	k.ball(body,Vector3(0,0.44,0.19),Vector3(0.41,0.45,0.23),face,0.08,20)
	k.ball(body,Vector3(0,0.72,0),Vector3(0.79,0.22,0.74),scarf,0.0,24)
	k.jewel(body,Vector3(0,0.65,0.37),tip,0.29)
	for t in [-1,1]:
		k.ball(body,Vector3(t*0.22,0.58,-0.36),Vector3(0.24,0.55,0.14),scarf).rotation.z=t*0.65
		var foot=k.ball(self,Vector3(t*0.18,0.13,0.04),Vector3(0.28,0.26,0.39),dark,0,20)
		feet.append(foot)
		var hand=k.ball(body,Vector3(t*0.37,0.48,0),Vector3(0.225,0.32,0.26),tip,0.12,20)
		hands.append(hand)
	k.ball(body,Vector3(0,1.09,0),Vector3(1.08,0.96,0.91),bright,0.16,32)
	if i==0:
		k.lathe(body,Vector3(0,1.17,0),[[0,0.51],[0.19,0.46,0.02],[0.36,0.33,0.06],[0.52,0.23,0.05],[0.7,0.15,-0.03],[0.84,0.085,-0.06],[1,0.001,0.01]],28,bright,0.19,true)
		for t in [-1,1]:
			k.lathe(body,Vector3(0.33*t,1.11,0),[[0,0.17],[0.18,0.2,0.025*t],[0.33,0.12,0.07*t],[0.55,0.001,0.16*t]],18,"ff6522",0.25,true)
		k.lathe(body,Vector3(0,1.29,0.27),[[0,0.15],[0.15,0.16],[0.3,0.09,0.045],[0.52,0.001,-0.01]],20,tip,0.4,true)
	else:
		k.lathe(body,Vector3(0,1.19,0),[[0,0.51],[0.17,0.45],[0.4,0.24,-0.02],[0.6,0.11,0.03],[0.79,0.001,0.11]],24,bright,0.16,true)
		for t in [-1,1]:
			for n in 2:
				var ear=k.lathe(body,Vector3(t*0.39,1.11+n*0.15,-0.03),[[-0.1,0.03],[0.22,0.164],[0.38,0.12],[0.62,0.001]],5,["8282fa","bcfaffdc"][n],0.29)
				ear.rotation.z=-t*(1.21-n*0.78)
		k.jewel(body,Vector3(0,1.51,0.32),"7285ff",0.48)
	k.ball(body,Vector3(0,1.075,0.206),Vector3(0.925,0.745,0.675),face,0.12,32)
	for t in [-1,1]:
		var eye=k.group(body,Vector3(t*0.187,1.09,0.512))
		eyes.append(eye)
		k.ball(eye,Vector3.ZERO,Vector3(0.109,0.164,0.07),"202034",0,20)
		k.ball(eye,Vector3(-0.017,0.038,0.035),Vector3.ONE*0.039,"ffffff",0.55)
		k.ball(body,Vector3(t*0.28,0.988,0.462),Vector3(0.129,0.067,0.055),"ff988d",0.13)
		k.rod(body,Vector3(0,0.969,0.535),Vector3(0.054*t,0.994,0.536),0.012,"472536")
	halo=k.aura(body,Vector3(0,1.2,-0.31),3.1,bright,0.41)
	k.ball(self,Vector3(0,0.01,0),Vector3(0.89,0.023,0.57),"16273868")
	if particles:
		sparks=GPUParticles3D.new()
		add_child(sparks)
		sparks.position=Vector3(0,0.4,-0.23)
		sparks.amount=16
		sparks.lifetime=0.63
		var pm=ParticleProcessMaterial.new()
		pm.spread=86
		pm.direction=Vector3.UP
		pm.gravity=Vector3(0,1.5,0)
		pm.initial_velocity_min=0.7
		pm.initial_velocity_max=1.9
		pm.scale_min=0.02
		pm.scale_max=0.09
		sparks.process_material=pm
		var m=SphereMesh.new()
		m.radial_segments=6
		m.rings=3
		m.material=k.mat(tip,2)
		sparks.draw_pass_1=m
	var ap=AnimationPlayer.new()
	ap.name="Motion"
	add_child(ap)
	var library=AnimationLibrary.new()
	var states=AnimationNodeStateMachine.new()
	for name_ in ["idle","run","jump","air","land","skill","use","death","win"]:
		var anim=Animation.new()
		anim.length=0.32 if name_=="run" else 1.3
		anim.loop_mode=Animation.LOOP_LINEAR
		var track=anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(track,"Doll:position:y")
		var amount={"run":0.09,"win":0.32,"idle":0.048,"skill":0.14}.get(name_,0.013)
		for j in 5: anim.track_insert_key(track,anim.length*j/4,amount*(1-cos(PI*j/2))/2)
		library.add_animation(name_,anim)
		var motion=AnimationNodeAnimation.new()
		motion.animation=name_
		states.add_node(name_,motion)
	ap.add_animation_library("",library)
	tree=AnimationTree.new()
	add_child(tree)
	tree.anim_player="../Motion"
	tree.tree_root=states
	tree.active=true
	tree.get("parameters/playback").start("idle")

func animate(state,side):
	if state!=pose:
		pose=state
		tree.get("parameters/playback").start(pose)
	dir=side

func _process(dt):
	timer+=dt
	blink-=dt
	if blink<0: blink=2.85+randf()*2
	for e in eyes: e.scale.y=0.08 if blink<0.1 or pose=="death" else 1.0
	var run=pose=="run"
	if sparks: sparks.emitting=run or pose in ["skill","win","death"]
	rotation.y=lerp_angle(rotation.y,dir*(0.87 if run else 0.22),dt*9)
	var stretch={"jump":1.12,"land":0.74,"death":0.48,"use":0.87,"skill":1.08}.get(pose,1.0)
	body.scale.y=lerpf(body.scale.y,stretch,min(1.0,dt*15))
	body.scale.x=1.0-(body.scale.y-1.0)*0.44
	body.rotation.z=sin(timer*3)*0.033-dir*(0.14 if run else 0.0)
	for j in 2:
		var f=sin(timer*19+PI*j) if run else 0.0
		feet[j].position.z=0.04+f*0.21
		feet[j].position.y=0.13+max(0,f)*0.13
		hands[j].position.z=-f*0.23
		var up=pose in ["skill","win","air"]
		hands[j].position.y=0.51+sin(timer*4)*0.03+(0.33 if up else 0.0)
		hands[j].rotation.z=(2*j-1)*(1.02 if up else 0.29)
	halo.scale=Vector3.ONE*(4.9 if pose=="skill" else 3.1)
