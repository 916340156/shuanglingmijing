extends "mesh_kit.gd"
const Avatar=preload("avatar.gd")
var cfg
var leaves=["368473","54a55b","629535","87b842"]
var stone=["455666","3b4758","536574","606e74"]
var light
var sky
var motes=[]
var shrine
var distant_layer
var showcase=false
var moss=["59a637","93cb3e","95cb49"]
func hero(parent,i):
	var p=Avatar.new()
	parent.add_child(p)
	p.make(self,i,cfg.particles)
	return p

func portal(parent,x,y,i):
	var t=group(parent,Vector3(x,y,-0.54))
	var c=[FIRE,ICE][i]
	ball(t,Vector3(0,1,0),Vector3(1.55,2.45,0.28),c,0.26)
	ball(t,Vector3(0,1,0.08),Vector3(1.33,2.19,0.25),["903243","1b5aa3"][i],0.18)
	for j in 17:
		var a=j*TAU/17
		var p=Vector3(0.9*sin(a),1+cos(a)*1.28,0)
		box(t,p,Vector3(0.42,0.33,0.5),"72817b" if j%2 else "516777").rotation.z=-a
		box(t,p+Vector3(0,0,0.26),Vector3(0.36,0.06,0.04),GOLD,0.3).rotation.z=-a
	box(t,Vector3(0,0,0),Vector3(2.15,0.28,1.25),"344553")
	jewel(t,Vector3(0,2.32,0.4),c,1.36)
	aura(t,Vector3(0,1,0.36),3,c,0.6)
	batch(t)

func gem(a,i):
	var c=["ff3031","18baff"][i]
	var j=jewel(a,Vector3.ZERO,c)
	aura(a,Vector3.ZERO,1.38,c,0.48)
	var tw=j.create_tween().set_loops()
	tw.tween_property(j,"rotation:y",TAU,3.4).from(0.0)

func tuft(t,p,s):
	for j in 5:
		var leaf=ball(t,p+Vector3((j-2)*0.088,0.12,0)*s,Vector3(0.115,r(0.3,0.62),0.09)*s,pick(moss),0,6)
		leaf.rotation.z=(2-j)*0.55

func shroom(t,p,s):
	rod(t,p,p+UP*0.48*s,0.126*s,"fff6d2",0.6)
	ball(t,p+UP*0.49*s,Vector3(0.73,0.46,0.73)*s,"ef6043",0.06)
	for j in 6:
		ball(t,p+Vector3(cos(j*2.1)*0.23,0.65,sin(j*2.1)*0.23)*s,Vector3.ONE*0.108*s,"fff5bc")

func ground(parent,g,kind,base):
	var x=(g[0]+g[1])*0.5
	var w=g[1]-g[0]
	var t=group(parent,Vector3(x,g[2],0))
	if kind=="slope":
		box(base,Vector3.ZERO,base.get_child(0).shape.size,"88be35")
		return
	if kind not in ["float","soil"]:
		var flow=ShaderMaterial.new()
		flow.shader=preload("../../assets/shaders/flow.gdshader")
		var c={"water":"139bedd9","lava":"ff4915","lake":"1a97f1e6","poison":"9625cb"}[kind]
		var edge={"water":"aaffff","lava":"ffdd27","lake":"aaffff","poison":"ffa6ff"}[kind]
		flow.set_shader_parameter("tint",Color(c))
		flow.set_shader_parameter("edge",Color(edge))
		box(t,Vector3(0,-0.49,0),Vector3(w,1.0,2.24),flow)
		box(t,Vector3(0,-2,0),Vector3(w,2.27,2.25),"314154")
		box(t,Vector3(0,0,1.1),Vector3(w,0.046,0.06),edge,1.1)
		for j in int(w*4):
			ball(t,Vector3(r(-w/2,w/2),r(0.01,0.2),r(-1,1)),Vector3.ONE*r(0.03,0.09),edge,1.1)
		batch(t)
		return
	var floating=kind=="float"
	box(t,Vector3(0,-0.28,0),Vector3(w,0.42,2.07),"685e52")
	if not floating:
		box(t,Vector3(0,-1.55,0),Vector3(w,2.65,2.03),"38405a")
		for j in 4:
			var n=ceili(w/1.04)+j%2
			for a in n:
				var h=r(0.66,0.88)
				box(t,Vector3(-w/2+w/n*(a+0.5),-0.75-j*0.74,0.22),Vector3(w/n-0.022,h,r(1.78,2.15)),pick(stone)).rotation.z=r(-0.07,0.07)
		for j in int(w*2):
			ball(t,Vector3(r(-w/2,w/2),-2.83,0.66),Vector3(r(0.5,1.7),r(0.8,2.5),1.44),"374d59",0,7)
	box(t,Vector3(0,-0.09,0),Vector3(w,0.2,2.37),"82b445")
	for j in ceili(w*4):
		var px=r(-w/2,w/2)
		ball(t,Vector3(px,-0.16,1.07),Vector3(r(0.41,0.81),r(0.23,0.48),0.58),pick(moss),0,8)
		if not floating and j%3==0:
			ball(t,Vector3(px,-0.37,1.3),Vector3(0.32,r(0.44,1.04),0.24),"478339",0,7)
		var p=Vector3(px,0,-0.9 if j%2 else 1.02)
		if j%4==0: tuft(t,p,r(0.44,0.89))
		elif j%9==0:
			var scale_=r(0.5,0.94)
			if not showcase or p.z<0: shroom(t,p,scale_)
		else: ball(t,p+UP*0.1,Vector3.ONE*r(0.055,0.144),pick(["fff6bb","ffac52","f39bc1"]),0.22,7)
	batch(t)

func tree(t,p,s,distant):
	var bark="305566" if distant else "493b4a"
	var shift=r(-1.0,1.0)
	var trunk=lathe(t,p,[[0,1.42],[1.7,0.86,0.1],[4,0.58,0.45],[6,0.69,0.2],[10,0.33,0.9],[15,0.02]],9,bark)
	trunk.scale=Vector3.ONE*s
	trunk.rotation.z=shift*0.15
	for j in 5:
		var d=1 if j%2 else -1
		var b=p+Vector3(0.34-shift*0.9,4.6+j*1.15,0)*s
		var end=b+Vector3(d*r(2.2,3.6),r(1.3,3),r(-1,1))*s
		rod(t,b,end,0.39*s,bark,0.32)
		for m in 4:
			ball(t,end+Vector3(r(-1.7,1.7),r(-0.5,0.9),r(-0.5,0.5))*s,Vector3(r(2.5,5),r(1.5,3),3)*s,pick(["387977","488e7d"] if distant else leaves),0,5 if distant else 8)
		if not distant:
			var a=end-Vector3(0,r(1,3.9),0)*s
			rod(t,a,end,0.033,"387947")
			for k in 6:
				ball(t,a.lerp(end,k/6.0),Vector3(0.24,0.41,0.18),"80ba52",0,6).rotation.z=0.69 if k%2 else -0.69

func pillar(t,p,s):
	rod(t,p,p+UP*4*s,0.58*s,"75858b",0.77)
	for h in [0.3,0.63,3.69,4.13]:
		box(t,p+UP*h*s,Vector3(1.4,0.32,1.4)*s,"89998e")
	box(t,p+UP*4.39*s,Vector3(1.54,0.22,1.53)*s,"6aab58")
	box(t,p+Vector3(0,2.92,0.53)*s,Vector3(0.32,0.32,0.1)*s,"99c4a4",0.24).rotation.z=0.785

func forest(parent,w,n):
	showcase=n==0
	rng.seed=5723+n*393
	motes.clear()
	var env=WorldEnvironment.new()
	sky=Environment.new()
	env.environment=sky
	parent.add_child(env)
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("fff6c8")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("ddeaff")
	sky.ambient_light_energy=0.42
	sky.fog_enabled=true
	sky.fog_mode=Environment.FOG_MODE_DEPTH
	sky.fog_depth_begin=33.2
	sky.fog_depth_end=66
	sky.fog_depth_curve=0.84
	sky.fog_density=1.0
	sky.fog_light_color=Color(["ade7db","b5edda","ffdaac","b6e7ff","abc3ff","ffeaaa"][n])
	sky.glow_enabled=cfg.quality>0
	sky.glow_intensity=0.48
	sky.ssao_enabled=cfg.quality==2 and RenderingServer.get_current_rendering_method()=="forward_plus"
	sky.ssao_intensity=1.35
	light=DirectionalLight3D.new()
	parent.add_child(light)
	light.rotation_degrees=Vector3(-48,-32,0)
	light.light_color=Color("ffe2b3")
	light.light_energy=0.69
	light.shadow_enabled=cfg.shadow>0
	light.shadow_blur=1.65
	light.directional_shadow_max_distance=48
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	var b=group(parent)
	distant_layer=group(parent)
	for layer in 3:
		for j in ceili(w/4)+6:
			var x=j*4.6+r(-1.6,1.6)-10
			var z=-21.0+layer*6.3+r(-1.2,1.2)
			tree(distant_layer if layer<2 else b,Vector3(x,-5.65,z),r(1.13,1.96),layer!=2)
	for j in ceili(w/2)+9:
		var p=Vector3(j*2-7,-3.6,-5.7)
		ball(b,p,Vector3(6,r(3.2,5.9),4),"3a756a",0,8)
		if j%4==0 and n!=0: pillar(b,p,r(1.27,2.1))
		for k in 7:
			ball(b,p+Vector3(r(-1.3,1.3),r(0.9,2.72),r(-1.4,1.4)),Vector3(2.4,1.94,2.2),pick(leaves),0,8)
	for side in [-1,1]:
		tree(b,Vector3(w/2+side*(w*0.5+0.9),-4,-2),1.16,false)
	if n==5 or n==0:
		var x=w*0.5+(2.5 if n==0 else 13.0)
		for d in [-1,1]: pillar(b,Vector3(x+d*4,-3,-7),2.44)
		box(b,Vector3(x,7.9,-7),Vector3(12,0.72,2),"7e9991")
		for j in 30:
			var a=TAU*j/30
			box(b,Vector3(x+cos(a)*3.48,3.93+sin(a)*3.48,-7),Vector3(0.4,0.66,0.6),"bcc992").rotation.z=a
		shrine=jewel(parent,Vector3(x,4.6,-6.7),"ffcb52",2.64)
		aura(parent,shrine.position,6,"ffdc65",0.49)
	for j in ceili(w*1.8)+18:
		var p=Vector3(r(-4,w+4),r(-3.95,-3.27),r(2.4,4.5))
		ball(b,p,Vector3(3.1,2.4,2.4),pick(["17434b","255953","143a48"]),0,8)
		tuft(b,p+UP*1.05,r(0.76,1.64))
		if j%9==0: shroom(b,p+UP*1.06,r(1.15,2.1))
	for j in int(w*3):
		var p=Vector3(r(-2,w+2),r(-1.2,8),r(-4,1))
		ball(b,p,Vector3.ONE*r(0.024,0.081),"fff49c",1.3,6)
		if j%3==0 and cfg.particles:
			motes.append(aura(parent,p,0.47,"fff676",0.7))
	batch(b)
	batch(distant_layer)
	for layer in [distant_layer,b]:
		for piece in layer.get_children():
			if piece is GeometryInstance3D:
				piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return b
