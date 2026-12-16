extends SceneTree
const Stage=preload("../scripts/core/stage.gd")
const REST=[0,false,false,false,false]
var s
var a
var b
var errors=0
var stuck
var full=OS.get_cmdline_user_args().has("--all-gems")
func _initialize(): run.call_deferred()
func step(x=REST,y=REST):
	if stuck or s.ended!="": return
	await physics_frame
	s.tick(1.0/60,[x,y])
func wait_frames(n):
	for j in n: await step()
func go(x,y,jumps=[],jumps2=null):
	var triggers=[jumps.duplicate(),(jumps if jumps2==null else jumps2).duplicate()]
	var targets=[x,y]
	for f in 360:
		if stuck or s.ended!="": return
		var inp=[]
		var ready=true
		for i in 2:
			var p=s.heroes[i]
			var dx=targets[i]-p.position.x
			var fire=triggers[i].size()>0 and p.position.x>=triggers[i][0] and p.is_on_floor()
			if fire: triggers[i].pop_front()
			var v=clamp((dx-p.velocity.x*0.048)*6,-1.0,1.0)
			if abs(dx)<0.105: v=0
			if abs(dx)>0.15 or not p.is_on_floor() or abs(p.velocity.x)>0.4 or fire: ready=false
			inp.append([v,fire,true,false,false])
		if ready: return
		await step(inp[0],inp[1])
	stuck=true
	print("stuck ",targets)
func action(i,use=false):
	var input=[0,false,false,not use,use]
	await step(input if i==0 else REST,input if i==1 else REST)
	await wait_frames(8)
func ride(key):
	var m=s.machines.nodes[key]
	for j in 500:
		if stuck or s.ended!="": return
		if m.b.position.x<m.pos.x+0.26 and sin(m.time*0.91)<0: break
		await step()
	await go(m.pos.x,m.pos.x)
	if full:
		for j in 117:
			var x=m.b.position.x
			var target=m.pos.x+(m.d.end-m.pos.x)*(1-cos((m.time+0.09)*0.91))/2
			var cmd=[0.0 if a.is_on_floor() else clamp((target-x)*2.0,-1.0,1.0),abs(fposmod(m.time,TAU/0.91)-1.33)<0.01,true,false,false]
			await step(cmd,cmd)
	else: await wait_frames(117)
func run():
	for n in range(1,6):
		s=Stage.new()
		root.add_child(s)
		s.init(n)
		a=s.heroes[0]
		b=s.heroes[1]
		stuck=false
		await wait_frames(16)
		match n:
			1:
				if full:
					await go(10.35,9.3,[],[4.68])
					await go(10.35,9.3,[],[9.1])
					await go(17.1,12.3,[10.3,15.55],[])
				else: await go(10.35,10.35,[],[4.68])
				await go(19.4,21.6,[10.46,15.4] if not full else [16.85],[15.4])
			2:
				await go(5.3,5.3)
				await go(5.3,9.9)
				await action(1,true)
				if full:
					await go(11.45,10,[ ],[9.7])
					await go(22.48,19.7,[11.35],[10.05])
					await go(22.48,19.7,[22.3],[])
					await go(21.4,23.6)
				else: await go(21.4,23.6,[11.53])
			3:
				await go(5.65,3.1)
				if full:
					await go(5.65,4.4,[],[3.1])
					await go(8.04,8.04,[5.6],[4.22])
				else: await go(8.04,8.04,[5.6],[5.25])
				await ride("raft")
				if full:
					await go(20.8,19,[15.2])
					await go(20.8,19,[],[18.8])
					await go(20.8,20.8)
				else: await go(20.8,20.8,[15.2])
				var up=s.machines.nodes.up
				for f in 360:
					if up.b.position.y<0 and sin(up.time*1.12)<0: break
					await step()
				await go(22.75,22.75)
				await wait_frames(98)
				await go(26.4,28.6,[22.3])
			4:
				if full: await go(4.3,4.9,[],[3.1])
				else: await go(4.3,4.9)
				await action(1)
				if full:
					await go(13.9,9)
					await go(13.9,9,[13.7],[8.83])
				await go(14,14)
				await action(0)
				await go(17.5,19.7)
				await action(0,true)
				await action(1,true)
				if full:
					await go(19.88,19.72)
					await go(25.4,27.6,[21.28,23.5])
				else: await go(25.4,27.6,[21.28,23.5])
			5:
				await go(4.3,4.3)
				await go(4.3,7.7)
				await action(1,true)
				await go(8,9.52)
				await action(1)
				if full:
					await go(13.3,18.36)
					await go(13.3,18.36,[13.1],[18.13])
				await go(18.5,18.5)
				await ride("ferry")
				await go(28.45,28.45,[25.1])
				await action(0)
				await go(32.19,33.51,[30.52])
				if full:
					await go(36.5,32.27)
					await go(36.5,32.27,[36.34],[32.12])
				await go(35.3,37.6)
		print("stage ",n," ",s.ended," ",a.position," ",b.position," gems ",s.counts," time %.2f"%s.clock)
		if s.ended!="win" or (full and s.counts!=s.total):
			errors+=1
			for it in s.gems:
				if it[0].visible: print("missed ",it[0].position)
		s.queue_free()
		await physics_frame
	quit(errors)
