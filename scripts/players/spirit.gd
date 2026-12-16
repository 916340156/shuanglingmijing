extends CharacterBody3D
var idx
var grace=0.0
var buffer=0.0
var pose="idle"
var action_time=0.0
var visual
var face=1
var step=0.0
signal feedback(i,kind)

func setup(i):
	idx=i
	collision_layer=2
	collision_mask=1
	floor_snap_length=0.23
	floor_max_angle=0.9
	platform_on_leave=PLATFORM_ON_LEAVE_DO_NOTHING
	var c=CollisionShape3D.new()
	c.shape=CapsuleShape3D.new()
	c.shape.radius=0.32
	c.shape.height=1.28
	c.position.y=0.64
	add_child(c)

func act(kind,secs):
	pose=kind
	action_time=secs
	feedback.emit(idx,kind)

func tick(dt,inp):
	var floor_before=is_on_floor()
	if floor_before: grace=0.105
	else: grace=max(0.0,grace-dt)
	buffer=0.13 if inp[1] else max(0.0,buffer-dt)
	velocity.x=move_toward(velocity.x,inp[0]*5.6,(49 if floor_before else 32)*dt)
	if inp[0]!=0: face=sign(inp[0])
	action_time-=dt
	velocity.y=max(-21.0,velocity.y-24*dt)
	if grace>0 and buffer>0:
		grace=0
		buffer=0
		velocity.y=9.65
		act("jump",0.15)
	if not inp[2] and velocity.y>4.1: velocity.y=4.1
	if inp[3]: act("skill",0.42)
	if inp[4]: act("use",0.32)
	velocity.z=0
	move_and_slide()
	position.z=0
	if not floor_before and is_on_floor() and action_time<=0: act("land",0.11)
	if action_time<=0:
		pose=("run" if abs(velocity.x)>0.2 else "idle") if is_on_floor() else "air"
	step-=dt
	if pose=="run" and step<=0:
		step=0.25
		feedback.emit(idx,"step")
