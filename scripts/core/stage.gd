extends Node3D
const Spirit=preload("../players/spirit.gd")
const Cam=preload("../camera/duo_camera.gd")
var data
var heroes=[]
var gems=[]
var pools=[]
var counts=[0,0]
var total=[0,0]
var cam
var ended=""
var clock=0.0
var art
var machines
var index
signal sound(i,kind)

func shape(node,pos,dims):
	node.position=pos
	var col=CollisionShape3D.new()
	col.shape=BoxShape3D.new()
	col.shape.size=dims
	node.add_child(col)
	add_child(node)
	return node

func area(pos,dims):
	var a=Area3D.new()
	a.collision_layer=0
	a.collision_mask=2
	return shape(a,pos,dims)

func init(n,artist=null):
	index=n
	art=artist
	data=JSON.parse_string(FileAccess.get_file_as_string("res://resources/levels/%s.json"%n))
	cam=Cam.new()
	add_child(cam)
	cam.setup(data.width)
	for x in [-0.5,data.width+0.5]:
		shape(StaticBody3D.new(),Vector3(x,2,0),Vector3(1,20,4))
	for g in data.ground:
		var kind=g[3] if g.size()>3 else "soil"
		var h=0.46 if kind=="float" else 5.0
		var w=g[1]-g[0]
		var loc=Vector3((g[0]+g[1])*0.5,g[2],0)
		var base=shape(StaticBody3D.new(),loc-Vector3.UP*h*0.5,Vector3(w,h,2))
		if kind=="float":
			base.collision_layer=4
		elif kind=="slope":
			base.rotation.z=atan(g[4]/w)
			base.position=loc+Vector3.UP*g[4]/2-base.basis.y*0.22
			base.get_child(0).shape.size=Vector3(Vector2(w,g[4]).length(),0.44,2)
		elif kind!="soil":
			var a=area(loc+Vector3.UP*0.08,Vector3(w-0.15,0.22,2))
			pools.append([a,kind,g])
		if art: art.ground(self,g,kind,base)
	for i in 2:
		var p=Spirit.new()
		p.setup(i)
		p.position=Vector3(data.start[i],0.07,0)
		add_child(p)
		heroes.append(p)
		p.feedback.connect(func(id,kind):sound.emit(id,kind))
		if art:
			p.visual=art.hero(p,i)
			art.portal(self,data.exit[i],data.exit[2],i)
	for item in data.gems:
		var i=int(item[0])
		var a=area(Vector3(item[1],item[2],0),Vector3(0.52,0.58,1.3))
		gems.append([a,i])
		total[i]+=1
		if art: art.gem(a,i)
	machines=preload("../mechanisms/circuit.gd").new()
	machines.init(self)
	cam.track(heroes[0].position,heroes[1].position,10.0)

func finish(kind):
	ended=kind
	for p in heroes:
		p.pose=kind
		if art: p.visual.animate(kind,p.face)
	sound.emit(-1,kind)

func tick(dt,commands):
	if ended!="": return
	clock+=dt
	if machines: machines.update(dt,commands)
	for i in 2:
		var p=heroes[i]
		var on_ledge=false
		for g in data.ground:
			if g.size()>3 and g[3]=="float" and p.position.y>=g[2]-0.03 and p.velocity.y<=0:
				on_ledge=true
		p.collision_mask=5 if on_ledge else 1
		p.tick(dt,commands[i])
		if art: p.visual.animate(p.pose,p.face)
		if p.position.y < -3.4:
			finish("death")
			return
		for pool in pools:
			if pool[0].overlaps_body(p) and pool[1]!=["lava","water"][i]:
				if pool[1]=="lake" and (i==1 or machines.frozen(pool[2][4])): continue
				finish("death")
				return
		for item in gems:
			if item[1]==i and item[0].visible and item[0].overlaps_body(p):
				item[0].hide()
				counts[i]+=1
				sound.emit(i,"gem")
	cam.track(heroes[0].position,heroes[1].position,dt)
	for i in 2:
		var p=heroes[i]
		if abs(p.position.x-data.exit[i])>0.8 or abs(p.position.y-data.exit[2])>0.3 or not p.is_on_floor(): return
	finish("win")
