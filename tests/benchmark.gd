extends SceneTree
func _initialize(): run.call_deferred()
func run():
	var game=preload("../scenes/Main.tscn").instantiate()
	root.add_child(game)
	game.cfg.resolution=2
	game.apply_config(true)
	game.level=5
	game.start()
	for j in 9: await RenderingServer.frame_post_draw
	var start=Time.get_ticks_usec()
	for j in 45: await RenderingServer.frame_post_draw
	print("45 frames ",root.get_texture().get_size()," FPS=",45000000.0/(Time.get_ticks_usec()-start)," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," tris=",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	game.exit_game()
