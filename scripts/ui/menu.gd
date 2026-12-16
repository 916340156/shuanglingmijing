extends Control
var game
var font
var heading
var clock=0.0
var regions=[]
var glow=0.0
var col1=Color("ff9b65")
var col2=Color("80edff")
var ivory=Color("fff4d2")
var gold=Color("ffda84")
var muted=Color("b1d4cc")
var ink=Color("103737")
var veil=Color("071e2ae5")
var grad
var marker=[0.0,0.0]
const W=1920
func init(g):
	game=g
	font=load("res://assets/fonts/Grove.otf")
	heading=load("res://assets/fonts/Title.otf")
	size=Vector2(1920,1080)
	grad=GradientTexture2D.new()
	grad.gradient=Gradient.new()
	grad.gradient.offsets=PackedFloat32Array([0,0.25,0.59,1])
	grad.gradient.colors=PackedColorArray([Color("031928f5"),Color("052732e6"),Color("06252e36"),Color("05263202")])
func _process(dt):
	clock+=dt
	glow=max(0,glow-dt*5)
	queue_redraw()
func text(s,x,y,sz=32,c=Color.WHITE,w=0,align=0,title=false):
	var f=heading if title else font
	var pos=Vector2(x,y+sz*0.36)
	if w<=0: w=1800
	draw_string(f,pos,str(s),align,w,sz,c)
func mid(s,x,y,sz=32,c=Color.WHITE,w=860,title=false):
	text(s,x-w/2.0,y,sz,c,w,1,title)
func rect(x,y,w,h,c,r=18,stroke=Color.TRANSPARENT,thick=2):
	var st=StyleBoxFlat.new()
	st.bg_color=c
	st.set_corner_radius_all(r)
	st.border_color=stroke
	st.set_border_width_all(thick)
	draw_style_box(st,Rect2(x,y,w,h))
func diamond(x,y,r,c):
	draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r*1.26),Vector2(x+r,y),Vector2(x,y+r*1.26)]),c)
func rule(x,y,w):
	for sign_ in [-1,1]:
		draw_line(Vector2(x+sign_*23,y),Vector2(x+sign_*w,y),Color("ebcb857f"),2,true)
		diamond(x+sign_*w,y,4,gold)
	diamond(x,y,9,gold)
	diamond(x,y,5,ink)
func choices(items,x,y,w=500,h=77,dy=94):
	for i in items.size():
		var focus=game.cursor==i
		var yy=y+i*dy
		var offset=(5+6*glow) if focus else 0
		regions.append([Rect2(x,yy,w,h),i])
		rect(x-offset,yy,w+2*offset,h,gold if focus else Color("113941e3"),h/2,Color("fff6bc") if focus else Color("88b6aa66"))
		var s=items[i]
		if s is Array:
			text(s[0],x+41,yy+h/2,30,ink if focus else ivory,w*0.56)
			text("‹   "+str(s[1])+"   ›",x+0.45*w-38,yy+h/2,28,ink if focus else gold,0.55*w,2)
		else:
			mid(s,x+w/2,yy+h/2,33,ink if focus else ivory,w-60)
			if focus:
				for d in [-1,1]:
					diamond(x+w/2+d*(w/2-42+sin(clock*3)*4),yy+h/2,7,ink)
func footer(s=""):
	if s=="": s=game.keys("↑ ↓   选择      Enter   确认      Esc   返回","十字键   选择      ×   确认      ○   返回","十字键   选择      A   确认      B   返回")
	mid(s,960,1008,25,muted,1740)
func panel(title,sub=""):
	draw_rect(Rect2(0,0,1920,1080),Color("0417239f"))
	rect(350,58,1220,897,Color("092a33f5"),48,Color("87b5a87d"))
	mid(title,960,154,62,ivory,1050,true)
	rule(960,224,320)
	mid(sub,960,276,27,muted,1120)
	footer()
func main():
	draw_texture_rect(grad,Rect2(0,0,W,1080),false)
	rule(454,127,205)
	mid("双灵秘境",454,254,149,Color("071a27"),825,true)
	mid("双灵秘境",454,244,149,ivory,825,true)
	mid("E L E M E N T A L    D U O",454,373,34,gold,710,true)
	choices(["开始冒险","关卡选择","游戏设置","制作名单","退出游戏"],216,459,476,73,94)
	text(game.keys("↑ ↓  选择      Enter  确认","十字键  选择      ×  确认","十字键  选择      A  确认"),219,999,24,muted)
func draw_join():
	draw_texture_rect(grad,Rect2(0,0,W,1080),false)
	rect(86,79,837,921,Color("072733ec"),48,Color("78aa9877"))
	mid("结伴出发",505,169,64,ivory,780,true)
	rule(505,236,252)
	var pads=game.pads
	for i in 2:
		var y=315+i*109
		var id=pads.slots[i].device
		rect(159,y-45,692,90,Color("16414a"),23)
		text(["炎灵","霜灵"][i],195,y,34,[col1,col2][i])
		var label=game.device_name(id)
		if i and pads.solo: label="单人切换"
		text(label,315,y,26,ivory,393)
		if id!=-1: text("就绪",746,y,26,gold)
	mid("手柄按 "+game.keys("× / A","×","A")+" 加入   ·   键盘按 Q 或右 Shift 加入",505,527,26,muted,790)
	mid("同一键盘可直接出发   ·   单人用 Tab 或 R3 切换",505,574,24,muted,785)
	choices(["进入第 %02d 关"%game.level,["游玩方式","单人" if pads.solo else "双人"],"重新分配","返回"],197,628,615,67,81)
func levels():
	panel("森林遗迹","第 一 章     /     选 择 关 卡")
	for j in 5:
		var i=j+1
		var y=342+j*108
		var sel=game.cursor==j
		var unlocked=i<=game.save.unlocked
		var rec=game.save.results.get(i)
		regions.append([Rect2(449,y,1022,88),j])
		rect(449,y,1022,88,Color("255458") if sel else Color("113740"),22,gold if sel else Color("38605b"))
		text("%02d"%i,491,y+44,36,gold if unlocked else muted)
		text(game.levels[j].title,592,y+44,34,ivory if unlocked else muted)
		if rec:
			text("%.2f 秒     ◆ %d / %d"%[rec[1],rec[2]+rec[3],game.levels[j].gems.size()],882,y+44,25,muted)
			text("★".repeat(rec[0])+"☆".repeat(3-rec[0]),1291,y+44,33,gold)
		else: text("等待探索" if unlocked else "尚未解锁",1282,y+44,27,muted)
func hud():
	var s=game.stage
	var pads=game.pads
	for j in 2:
		var x=48 if j==0 else 1492
		rect(x,38,380,84,veil,42)
		var c=[col1,col2][j]
		diamond(x+45,80,17,c)
		text(["炎灵","霜灵"][j],x+82,80,32,c)
		text("%d / %d"%[s.counts[j],s.total[j]],x+192,80,31,ivory)
		var dev=pads.slots[0 if pads.solo else j].device
		text(("●" if pads.active==j else "○") if pads.solo else ("P%d"%(j+1) if dev>=0 else "键盘"),x+305,80,24,muted)
		var p=s.heroes[j]
		if game.locate>0 or (pads.solo and j==pads.active) or s.heroes[0].position.distance_to(s.heroes[1].position)<0.81:
			var at=s.cam.unproject_position(p.position+Vector3.UP*2.63)
			at.x+=(-34 if j==0 else 34)
			rect(at.x-39,at.y-26,78,52,veil,21)
			mid(["炎","霜"][j],at.x,at.y,29,c,76)
	rect(703,36,514,87,veil,42)
	mid("%02d   %s    ·    %02d:%02d"%[s.index,s.data.title,int(s.clock/60),int(s.clock)%60],960,79,32,ivory)
	var msg=game.prompt()
	if msg!="":
		var w=clamp(font.get_string_size(msg,0,-1,27).x+88,520,1810)
		rect(960-w/2,956,w,77,veil,38)
		mid(msg,960,994,27,ivory,w-28)
	if s.ended=="death":
		draw_rect(Rect2(0,0,1920,1080),Color("16112972"))
		mid("一起再试一次",960,511,68,ivory,960,true)
func _draw():
	if not game or not game.pads: return
	regions.clear()
	match game.mode:
		"main": main()
		"join": draw_join()
		"levels": levels()
		"play": hud()
		"pause":
			panel("旅途暂停",game.stage.data.title)
			choices(["继续冒险","重新挑战","游戏设置","关卡选择","返回主菜单"],656,348,608,76,104)
		"lost":
			panel("手柄已断开","重新连接后按 × / A 绑定空位，也可以改用键盘。")
			choices(["使用键盘补位","返回主菜单"],659,453,602)
		"win":
			var s=game.stage
			var best=game.save.results[s.index]
			panel("森林重焕生机" if s.index==5 else "双灵归位",s.data.title+"    ·    第 %02d 关"%s.index)
			mid("★".repeat(game.stars)+"☆".repeat(3-game.stars),960,381,88,gold)
			mid("%.2f 秒     ·     水晶  %d / %d     ·     最快  %.2f 秒"%[s.clock,s.counts[0]+s.counts[1],s.data.gems.size(),best[1]],960,492,34,ivory,1100)
			mid("通关、收齐水晶、%d 秒内完成各得一星"%s.data.par,960,556,26,muted)
			choices(["下一关" if s.index<5 else "返回主菜单","重新挑战","关卡选择"],655,625,610)
		"settings","mapping":
			panel("游戏设置" if game.mode=="settings" else "手柄按键",game.notice if game.notice!="" else "左右调整    ·    上下选择    ·    返回时自动保存")
			var rows=game.rows()
			var start=clampi(game.cursor-3,0,max(0,rows.size()-7))
			var real=game.cursor
			game.cursor-=start
			choices(rows.slice(start,start+7),492,332,936,70,83)
			game.cursor=real
			for pair in regions: pair[1]+=start
			rect(1471,336,6,563,Color("315255"),3)
			rect(1471,336+start*563.0/rows.size(),6,7*563.0/rows.size(),gold,3)
		"credits":
			panel("制作名单","ELEMENTAL DUO    /    森林遗迹")
			mid("游戏设计、美术、程序与音乐",960,409,34,muted)
			mid("双灵秘境制作组  ·  Codex",960,487,43,ivory)
			mid("引擎  Godot Engine    /    字体  Noto CJK",960,617,31,muted)
			mid("完整许可见游戏目录 LICENSES.txt",960,681,27,muted)
			choices(["返回"],704,779,512)
	if game.debug:
		rect(48,141,490,60,veil,14)
		text("%d FPS  ·  %d draws  ·  %d nodes"%[Engine.get_frames_per_second(),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),Performance.get_monitor(Performance.OBJECT_NODE_COUNT)],68,171,23)
