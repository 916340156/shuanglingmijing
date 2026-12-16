extends SceneTree
var g
func _initialize(): run.call_deferred()
func snap(tag):
	for f in 4: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("DUO_CAPTURE")+"/"+tag+".png")
func run():
	g=preload("../scenes/Main.tscn").instantiate()
	root.add_child(g)
	await snap("title")
	g.handle("ok",-1)
	await snap("join")
	g.handle("ok",-1)
	await snap("forest")
	g.handle("pause",-1)
	g.cursor=2
	g.handle("ok",-1)
	await snap("settings")
	g.level=5
	g.start()
	await snap("last")
	g.exit_game()
