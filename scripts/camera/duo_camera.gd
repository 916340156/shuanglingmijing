extends Camera3D
var limit=20.0

func setup(w):
	limit=w
	projection=PROJECTION_ORTHOGONAL
	keep_aspect=KEEP_WIDTH
	rotation_degrees.x=-14
	current=true

func track(a,b,dt):
	var extent=clampf(max(19.8,max(abs(a.x-b.x)+6.0,abs(a.y-b.y)*1.8+9.0)),19.8,limit+3.0)
	var x=clampf((a.x+b.x)*0.5,extent*0.5-1,limit+1-extent*0.5) if extent<limit+2 else limit*0.5
	var y=max(1.35,(a.y+b.y)*0.36+1.15)
	var smooth=1-exp(-4.5*dt)
	size=lerpf(size,extent,smooth)
	position=position.lerp(Vector3(x,y,0)+basis.z*32,smooth)
