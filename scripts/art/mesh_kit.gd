extends RefCounted
var cache={}
var mats={}
var rng=RandomNumberGenerator.new()
const UP=Vector3.UP
const GOLD="ffd474"
const FIRE="ff532a"
const ICE="37daff"

func r(a,b):
	return rng.randf_range(a,b)
func pick(arr):
	return arr[rng.randi()%arr.size()]
func group(parent,pos=Vector3.ZERO):
	var node=Node3D.new()
	parent.add_child(node)
	node.position=pos
	return node

func mat(hex,glow=0.0):
	if hex is Material: return hex
	var id=str(hex)+"@"+str(glow)
	if not mats.has(id):
		if hex in ["455666","3b4758","536574","606e74","75858b","425064","a96437","754025","493b4a","82b445","93cb3e","59a637","95cb49"]:
			var pat=ShaderMaterial.new()
			pat.shader=preload("../../assets/shaders/terrain.gdshader")
			pat.set_shader_parameter("tint",Color(hex))
			pat.set_shader_parameter("mode",1.0 if hex in ["a96437","754025","493b4a"] else (2.0 if hex in ["82b445","93cb3e","59a637","95cb49"] else 0.0))
			mats[id]=pat
			return pat
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(hex)
		m.roughness=0.79
		if m.albedo_color.a<1: m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		if glow>0:
			m.emission_enabled=true
			m.emission=Color(hex)
			m.emission_energy_multiplier=glow
		mats[id]=m
	return mats[id]

func mesh(parent,m,pos,dims,c,glow=0.0):
	var node=MeshInstance3D.new()
	node.mesh=m
	node.material_override=mat(c,glow)
	parent.add_child(node)
	node.position=pos
	node.scale=dims
	return node

func box(parent,pos,dims,c,glow=0.0):
	if not cache.has("box"): cache.box=BoxMesh.new()
	return mesh(parent,cache.box,pos,dims,c,glow)

func ball(parent,pos,dims,c,glow=0.0,detail=12):
	if not cache.has(detail):
		var m=SphereMesh.new()
		m.radial_segments=detail
		m.rings=maxi(2,detail/2-1)
		cache[detail]=m
	return mesh(parent,cache[detail],pos,dims,c,glow)

# Profiles use height, radius and optional lateral displacement.
func lathe(parent,pos,rows,sides,c,glow=0.0,smooth=false):
	var id=str(rows)+str(sides)+str(smooth)
	if not cache.has(id):
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		if not smooth: st.set_smooth_group(-1)
		var rings=[]
		for row in rows:
			var ring=[]
			for j in sides:
				var a=TAU*j/sides
				ring.append(Vector3(cos(a)*row[1]+(row[2] if row.size()>2 else 0.0),row[0],sin(a)*row[1]))
			rings.append(ring)
		for i in rows.size()-1:
			for j in sides:
				var k=(j+1)%sides
				for v in [rings[i][j],rings[i][k],rings[i+1][j],rings[i+1][j],rings[i][k],rings[i+1][k]]:
					st.add_vertex(v)
		st.generate_normals()
		cache[id]=st.commit()
	return mesh(parent,cache[id],pos,Vector3.ONE,c,glow)

func rod(parent,a,b,radius,c,top=1.0,sides=8,glow=0.0):
	var key="rod"+str(top)+str(sides)
	if not cache.has(key):
		var cy=CylinderMesh.new()
		cy.top_radius=top
		cy.bottom_radius=1
		cy.height=1
		cy.radial_segments=sides
		cache[key]=cy
	var m=mesh(parent,cache[key],(a+b)*0.5,Vector3.ONE,c,glow)
	m.basis=Basis(Quaternion(UP,(b-a).normalized())).scaled_local(Vector3(radius,a.distance_to(b),radius))
	return m

func aura(parent,pos,d,c,energy):
	if not cache.has("quad"): cache.quad=QuadMesh.new()
	var key="a"+c+str(energy)
	if not mats.has(key):
		var m=ShaderMaterial.new()
		m.shader=preload("../../assets/shaders/aura.gdshader")
		m.set_shader_parameter("tint",Color(Color(c),energy))
		mats[key]=m
	var o=mesh(parent,cache.quad,pos,Vector3(d,d,1),mats[key])
	o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o

func jewel(parent,pos,c,s=1.0):
	var j=lathe(parent,pos,[[-0.42,0.001],[0.05,0.27],[0.22,0.2],[0.35,0.001]],6,c,0.48)
	j.scale=Vector3.ONE*s
	lathe(j,Vector3(0,0.07,0.225),[[-0.19,0.001],[0,0.057],[0.16,0.001]],4,"fffbd3",0.7)
	return j

func batch(node):
	var buckets={}
	for o in node.get_children():
		if o is MeshInstance3D:
			var key=str(o.mesh.get_instance_id())+"-"+str(o.material_override.get_instance_id())
			if not buckets.has(key): buckets[key]=[]
			buckets[key].append(o)
	for arr in buckets.values():
		if arr.size()<3: continue
		var obj=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=arr[0].mesh
		mm.instance_count=arr.size()
		obj.material_override=arr[0].material_override
		obj.multimesh=mm
		obj.cast_shadow=arr[0].cast_shadow
		node.add_child(obj)
		for i in arr.size():
			mm.set_instance_transform(i,arr[i].transform)
			arr[i].free()
