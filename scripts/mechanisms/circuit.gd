extends RefCounted
var stage
var nodes={}
var art
func init(world):
	stage=world
	art=stage.art
	for d in stage.data.devices:
		var p=Vector3(d.x,d.get("y",0),0)
		var obj
		var b
		match d.type:
			"gate","wall":
				b=stage.shape(StaticBody3D.new(),p+Vector3.UP*2,Vector3(0.68,4,2.6))
			"box":
				b=stage.shape(StaticBody3D.new(),p+Vector3.UP*0.58,Vector3(1.16,1.16,1.6))
			"lift","ferry":
				b=stage.shape(AnimatableBody3D.new(),p-Vector3.UP*0.21,Vector3(2.72,0.42,2.12))
				b.sync_to_physics=false
			"freeze":
				var ends=d.range
				b=stage.shape(StaticBody3D.new(),Vector3((ends[0]+ends[1])/2,-0.09,0),Vector3(ends[1]-ends[0],0.18,2.35))
				b.collision_layer=0
				b.visible=false
			_:
				b=stage.area(p+Vector3.UP*0.14,Vector3(1.5,0.38,2))
		obj=Node3D.new()
		stage.add_child(obj)
		obj.position=p
		var item={"d":d,"b":b,"v":obj,"pos":p,"on":false,"time":0.0,"lamp":null}
		nodes[d.id]=item
		if art: decorate(item)
func decorate(m):
	var k=art
	var b=m.b
	var v=m.v
	var d=m.d
	var gold="eab557"
	var c={"fire":"ff4815","frost":"21d2ff","freeze":"27ddff"}.get(d.type,gold)
	match d.type:
		"wall":
			for i in 7:
				var ic=k.lathe(b,Vector3(k.r(-0.21,0.21),-2,-0.92+i*0.3),[[0,0.32],[3,0.37],[4.38,0.005]],6,k.pick(["69caffe1","b3f3ffe4","76e2ffe6"]),0.15)
				ic.scale.y=k.r(0.82,1.14)
			k.jewel(b,Vector3(0,0,0.99),"ff5734")
		"gate":
			for i in 5:
				k.box(b,Vector3(0,i*0.8-1.6,0),Vector3(0.79,0.77,2.47),"425064")
			for h in [-1.85,1.86,0]:
				k.box(b,Vector3(0,h,0),Vector3(0.88,0.16,2.61),gold)
			k.jewel(b,Vector3(0,0,1.35),gold)
		"freeze":
			var width=d.range[1]-d.range[0]
			for i in ceili(width*2):
				k.box(b,Vector3((i+0.5)*width/ceili(width*2)-width/2,0.09,0),Vector3(width/ceili(width*2)-0.01,0.19,2.41),"aaf5ffd9",0.36)
				k.rod(b,Vector3((i+0.5)*width/ceili(width*2)-width/2,0,1.12),Vector3((i+0.5)*width/ceili(width*2)-width/2,-k.r(0.22,0.76),1.12),0.17,"bdefff",0,5)
		"lift","ferry":
			for j in 7:
				k.box(b,Vector3((j-3)*0.392,0,0),Vector3(0.375,0.41,2.1),"a96437")
			for h in [-0.88,0.88]:
				k.box(b,Vector3(h,0,0),Vector3(0.16,0.45,2.2),gold)
			for i in [-1,1]:
				var s=1 if d.type=="lift" else -1
				k.box(b,Vector3(i*0.106,0,1.16),Vector3(0.29,0.086,0.05),"fff894",0.65).rotation.z=-i*0.61*s
		"box":
			k.box(b,Vector3.ZERO,Vector3(1.15,1.15,1.56),"754025")
			for sign_ in [-1,1]:
				k.box(b,Vector3.ZERO,Vector3(1.33,0.12,1.61),"d49447").rotation.z=sign_*PI/4
				for a in [0,1]:
					k.box(b,Vector3(0.51*sign_*a,0.51*sign_*(1-a),0),Vector3(1.16,0.14,1.65),"eca255").rotation.z=a*PI/2
		"lever":
			k.box(v,Vector3(0,0.14,-0.34),Vector3(0.89,0.28,0.77),"4f4757")
			m.handle=k.group(v,Vector3(0,0.15,-0.34))
			k.rod(m.handle,Vector3.ZERO,Vector3.UP,0.07,gold)
			k.ball(m.handle,Vector3.UP,Vector3.ONE*0.35,"ff952a",0.44)
			m.handle.rotation.z=0.55
		"plate","duo":
			for j in (2 if d.type=="duo" else 1):
				var x=(j*2-1)*0.66 if d.type=="duo" else 0.0
				var col=["ff532a","37daff"][j] if d.type=="duo" else gold
				k.box(v,Vector3(x,0.056,0),Vector3(1.19,0.12,2.59),col,0.39)
				k.box(v,Vector3(x,-0.15,1.36),Vector3(0.43,0.43,0.1),col,0.4).rotation.z=PI/4
	if d.type in ["freeze","fire","frost"]:
		k.rod(v,Vector3(0,0,-0.57),Vector3(0,1,-0.57),0.26,"4d5171",0.8)
		k.jewel(v,Vector3(0,1.34,-0.57),c,1.13)
		k.aura(v,Vector3(0,1.33,-0.57),1.72,c,0.45)
	if d.type in ["freeze","fire","frost","lever","plate","duo"]:
		m.lamp=k.ball(v,Vector3(0,0.25,1.2),Vector3(0.37,0.14,0.13),"ffce49",0.56)
func frozen(id):
	return nodes[id].on

func powered(d):
	for id in d.get("all",[]):
		if not nodes[id].on: return false
	if d.has("any"):
		for id in d.any:
			if nodes[id].on: return true
		return false
	return true

func toggle(m,on):
	if on==m.on: return
	m.on=on
	if m.lamp: m.lamp.material_override=art.mat("5dff96" if on else "ffce49",0.7)
	if m.has("handle"): m.handle.rotation.z=-0.55 if on else 0.55
	if m.d.type=="freeze":
		m.b.visible=on
		m.b.collision_layer=1 if on else 0
	elif m.d.type in ["wall","gate"]:
		m.b.collision_layer=0 if on else 1
		if art:
			var target=m.pos.y+(-2.38 if on else 2.0)
			if m.has("anim"): m.anim.kill()
			m.anim=m.b.create_tween()
			m.anim.tween_property(m.b,"position:y",target,0.35 if on else 0.14)
		else: m.b.visible=not on
	stage.sound.emit(-1,"gate")

func update(dt,inputs):
	var players=stage.heroes
	for m in nodes.values():
		var d=m.d
		match d.type:
			"box":
				for i in 2:
					var p=players[i].position
					var dx=m.b.position.x-p.x
					var push=inputs[i][0]
					if abs(dx)<0.96 and dx*push>0 and abs(p.y-m.pos.y)<0.2:
						var new_x=clamp(m.b.position.x+push*dt*3.12,d.min,d.max)
						var other=players[1-i].position
						if abs(other.x-new_x)>0.91 or other.y>=1.14: m.b.position.x=new_x
			"plate":
				var pressed=false
				if d.get("heavy",false):
					for obj in nodes.values():
						if obj.d.type=="box" and abs(obj.b.position.x-d.x)<0.42: pressed=true
				else:
					for player in players:
						if m.b.overlaps_body(player) and player.is_on_floor(): pressed=true
				toggle(m,pressed)
			"duo":
				if not m.on and players[0].position.distance_to(m.pos-Vector3.RIGHT*0.66)<0.62 and players[1].position.distance_to(m.pos+Vector3.RIGHT*0.66)<0.62:
					toggle(m,true)
			"freeze","wall","fire","frost","lever":
				for i in 2:
					if players[i].position.distance_to(m.pos)>1.68: continue
					if d.type=="freeze" and i==1 and inputs[i][3]: toggle(m,true)
					if d.type=="wall" and i==0 and inputs[i][3]: toggle(m,true)
					if inputs[i][4]:
						if d.type=="lever":
							toggle(m,not m.on)
							break
						if d.type==["fire","frost"][i]: toggle(m,true)
	for m in nodes.values():
		var d=m.d
		if d.type=="gate":
			var open=powered(d)
			for p in players:
				if abs(p.position.x-d.x)<0.88 and m.on: open=true
			toggle(m,open)
		if d.type in ["lift","ferry"] and powered(d):
			m.time+=dt
			var f=(1.0-cos(m.time*(1.12 if d.type=="lift" else 0.91)))/2.0
			if d.type=="lift": m.b.position.y=lerpf(m.pos.y,d.end,f)-0.21
			else: m.b.position.x=lerpf(m.pos.x,d.end,f)
