extends SceneTree

func _initialize() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await process_frame
	await process_frame
	var game = get_root().get_node("Game")
	game.death_respawn_delay = 0.05
	var block_count := get_nodes_in_group("toggle_blocks").size()
	var spike_count := get_nodes_in_group("spikes").size()
	var head_count := get_nodes_in_group("head_bops").size()
	for index in range(50):
		game.begin_death("stress_test")
		await create_timer(0.15).timeout
		if get_nodes_in_group("players").size() != 1:
			push_error("player count changed on death %d" % (index + 1))
			quit(1)
		if get_nodes_in_group("toggle_blocks").size() != block_count:
			push_error("block count changed on death %d" % (index + 1))
			quit(1)
		if get_nodes_in_group("spikes").size() != spike_count:
			push_error("spike count changed on death %d" % (index + 1))
			quit(1)
		if get_nodes_in_group("head_bops").size() != head_count:
			push_error("head-bop count changed on death %d" % (index + 1))
			quit(1)
		if get_nodes_in_group("death_effects").size() != 0:
			push_error("death effect remained after death %d" % (index + 1))
			quit(1)
	print("DEATH_LIFECYCLE_TEST_PASS: 50 deaths; one player; stable gameplay object counts; zero lingering effects")
	quit(0)
