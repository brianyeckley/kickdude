extends SceneTree
# Temporary dev tool: loads a scene, waits, screenshots, quits.
# Usage: godot --path . -s dev_shot.gd -- <scene_path> <out_path> [wait_frames] [score]

func _init():
	var args = OS.get_cmdline_user_args()
	var scene_path = args[0] if args.size() > 0 else "res://scenes/game/game.tscn"
	var out_path = args[1] if args.size() > 1 else "/tmp/shot.png"
	var wait_frames = int(args[2]) if args.size() > 2 else 30
	var target_score = int(args[3]) if args.size() > 3 else 0
	await process_frame
	change_scene_to_file(scene_path)
	await process_frame
	await process_frame
	# Optionally force a scenery theme by simulating score-based transitions
	if target_score > 0 and current_scene and current_scene.has_method("change_scenery"):
		var times = target_score / 20
		for i in range(times):
			current_scene.change_scenery()
	for i in range(wait_frames):
		# Keep the arena calm so the player never dies mid-capture
		if current_scene and "spawn_timer" in current_scene:
			current_scene.spawn_timer = 999.0
		for e in get_nodes_in_group("enemies"):
			e.queue_free()
		await process_frame
	# For the storm theme, force a lightning strike so it shows in the capture
	if args.size() > 4 and args[4] == "lightning":
		var scenery = current_scene.get_node_or_null("Scenery")
		if scenery and scenery.has_method("_strike_lightning"):
			scenery._strike_lightning()
			await process_frame
			await process_frame
	var img = root.get_viewport().get_texture().get_image()
	img.save_png(out_path)
	print("SAVED: ", out_path)
	quit()
